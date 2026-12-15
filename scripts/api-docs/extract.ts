import type { Node, Parser } from 'web-tree-sitter';

/** One tracked Swift source, read once for a coherent inventory. */
export interface Source {
  path: string;
  text: string;
}

/** A nominal type, protocol or extension and its lexical/conformance context. */
export interface Container {
  id: string;
  file: string;
  name: string;
  kind: string;
  parent?: string;
  inherits: string[];
  restricted: boolean;
  signature: string;
}

/** A declaration's documentation contract before or after exclusion policy. */
export interface Declaration {
  file: string;
  line: number;
  column: number;
  kind: string;
  name: string;
  qualified: string;
  shape: string;
  container?: string;
  declaredContainer?: string;
  signature: string;
  doc: string;
  exclusion?: string;
}

/** Complete parse results, independent of whether comments satisfy coverage. */
export interface Inventory {
  sources: Source[];
  containers: Container[];
  declarations: Declaration[];
}

const kinds: Record<string, string> = {
  property_declaration: 'property',
  protocol_property_declaration: 'property',
  function_declaration: 'func',
  protocol_function_declaration: 'func',
  init_declaration: 'init',
  deinit_declaration: 'deinit',
  subscript_declaration: 'subscript',
  enum_entry: 'case',
  typealias_declaration: 'typealias',
  associatedtype_declaration: 'associatedtype',
  operator_declaration: 'operator',
};
const commentTypes = new Set(['comment', 'multiline_comment']);
const ignoredNodes = new Set(['comment', 'multiline_comment', 'import_declaration', 'directive', 'shebang_line']);

/** Explicit source exclusions; handwritten Core Data classes remain in scope. */
export function sourceExclusion(path: string): string | undefined {
  const name = path.split('/').at(-1)!;
  if (name.endsWith('+Generated.swift')) return 'generated source';
  if (path.split('/').some(part => /^(?:.*Tests|Tests)$/.test(part))) return 'test source';
  if (/^PreviewProvider\+.*\.swift$/.test(name)) return 'preview helper';
}

/** Witness identity deliberately uses syntax, not guessed Swift types. */
export function memberShape(kind: string, name: string, labels: string[] = [], isStatic = false): string {
  const normalizedKind = kind === 'associatedtype' ? 'typealias' : kind;
  const callable = ['func', 'init', 'subscript'].includes(kind);
  const identity = kind === 'init' || kind === 'subscript' ? kind : `${normalizedKind} ${name}`;
  return `${isStatic ? 'static ' : ''}${identity}${callable ? `(${labels.map(label => `${label}:`).join('')})` : ''}`;
}

function identifier(node: Node): string {
  if (node.type === 'user_type') {
    return node.namedChildren.filter(child => child.type === 'type_identifier').map(identifier).join('.');
  }
  return node.text.replaceAll('`', '');
}

function docComment(node: Node): string | undefined {
  if (node.type === 'comment' && node.text.startsWith('///')) return node.text.slice(3).replace(/^ ?/, '');
  if (node.type === 'multiline_comment' && node.text.startsWith('/**')) {
    const lines = node.text.slice(3, -2).split(/\r?\n/);
    const nonempty = lines.slice(1).filter(line => line.trim());
    const indent = nonempty.length ? Math.min(...nonempty.map(line => line.match(/^\s*/)![0].length)) : 0;
    return lines.map((line, index) => (index ? line.slice(indent) : line).replace(/^\* ?/, '')).join('\n').trim();
  }
}

function documentation(node: Node, source: string): string {
  const parts: string[] = [];
  let next = node;
  for (let previous = node.previousNamedSibling; previous; previous = previous.previousNamedSibling) {
    const text = docComment(previous);
    if (text === undefined || source.slice(previous.endIndex, next.startIndex).trim()) break;
    // A trailing comment on the previous declaration does not document this one.
    if (previous.previousNamedSibling?.endPosition.row === previous.startPosition.row) break;
    parts.unshift(text);
    next = previous;
  }
  // Attributes and modifiers can precede documentation inside the declaration node.
  for (const child of node.namedChildren) {
    if (child.type === 'modifiers') {
      for (const modifier of child.namedChildren) {
        const text = docComment(modifier);
        if (text !== undefined) parts.push(text);
      }
    } else if (commentTypes.has(child.type)) {
      const text = docComment(child);
      if (text !== undefined) parts.push(text);
    } else break;
  }
  return parts.join('\n').trim();
}

/** Remove implementation nodes and initializer expressions, not arbitrary braces. */
function signature(node: Node, source: string, requirement: boolean): string {
  const ranges: [number, number][] = [];
  const bodyTypes = new Set(['class_body', 'enum_class_body', 'protocol_body', 'function_body', 'computed_property', 'willset_didset_block']);
  function removeImplementations(parent: Node): void {
    const children = parent.children;
    for (let index = 0; index < children.length; index++) {
      const child = children[index];
      const field = parent.fieldNameForChild(index);
      const previous = children[index - 1];
      if (bodyTypes.has(child.type) && !(requirement && child.type === 'computed_property')) {
        ranges.push([child.startIndex, child.endIndex]);
      } else if (field === 'value' || field === 'default_value' || (parent.type === 'enum_type_parameters' && previous?.text === '=')) {
        let start = previous?.text === '=' ? previous.startIndex : child.startIndex;
        while (start > parent.startIndex && /[ \t]/.test(source[start - 1])) start--;
        ranges.push([start, child.endIndex]);
      } else if (commentTypes.has(child.type)) {
        ranges.push([child.startIndex, child.endIndex]);
      } else if (child.type === 'enum_type_parameters' || child.type === 'modifiers') {
        removeImplementations(child);
      }
    }
  }
  removeImplementations(node);
  let text = '';
  let start = node.startIndex;
  for (const [from, to] of ranges) {
    text += source.slice(start, from);
    start = to;
  }
  text += source.slice(start, node.endIndex);
  // Keep multiline signatures readable without indentation from enclosing types.
  const indent = node.startPosition.column;
  return text.split(/\r?\n/).map((line, index) => (index ? line.replace(new RegExp(`^ {0,${indent}}`), '') : line).trimEnd()).join('\n').trim().replace(/ +,/g, ',');
}

function parseDiagnostics(root: Node, file: string): string[] {
  const diagnostics: string[] = [];
  function visit(node: Node): void {
    if (node.isError || node.isMissing) {
      const excerpt = node.text.replace(/\s+/g, ' ').slice(0, 100);
      diagnostics.push(`${file}:${node.startPosition.row + 1}:${node.startPosition.column + 1}: Swift syntax ${node.isMissing ? `missing ${node.type}` : 'ERROR'}${excerpt ? ` near ${JSON.stringify(excerpt)}` : ''}`);
    }
    for (const child of node.children) if (child.hasError || child.isError || child.isMissing) visit(child);
  }
  visit(root);
  if (root.hasError && !diagnostics.length) diagnostics.push(`${file}: Swift parser reported an unlocated syntax error`);
  // The grammar treats conditional-compilation directives as independent nodes.
  // Check their structure explicitly rather than accepting truncated source files.
  const conditions: { node: Node; hasElse: boolean }[] = [];
  for (const node of root.descendantsOfType('directive')) {
    const directive = node.text.match(/^#(if|elseif|else|endif)\b/)?.[1];
    const current = conditions.at(-1);
    const report = (detail: string) => diagnostics.push(`${file}:${node.startPosition.row + 1}:${node.startPosition.column + 1}: Swift syntax ${detail}`);
    if (directive === 'if') conditions.push({ node, hasElse: false });
    else if (directive) {
      if (!current) report(`unmatched #${directive}`);
      else if (directive === 'endif') conditions.pop();
      else {
        if (current.hasElse) report(`#${directive} after #else`);
        if (directive === 'else') current.hasElse = true;
      }
    }
  }
  for (const { node } of conditions) diagnostics.push(`${file}:${node.startPosition.row + 1}:${node.startPosition.column + 1}: Swift syntax missing #endif for #if`);
  return diagnostics;
}

/** Inventory every source before coverage validation; never descend into executable scopes. */
export function extract(parser: Parser, sources: Source[]): Inventory {
  const containers: Container[] = [];
  const declarations: Declaration[] = [];
  const diagnostics: string[] = [];
  const includedSources = sources.filter(source => !sourceExclusion(source.path));
  for (const source of includedSources) {
    const tree = parser.parse(source.text);
    if (!tree) throw new Error(`${source.path}: Swift parser returned no syntax tree`);
    try {
      const errors = parseDiagnostics(tree.rootNode, source.path);
      diagnostics.push(...errors);
      if (errors.length) continue;
      function walk(scope: Node, container?: Container, inheritedExclusion?: string): void {
        for (const node of scope.namedChildren) {
          if (ignoredNodes.has(node.type)) continue;
          if (node.type === 'macro_invocation' && node.namedChildren[0]?.text === 'Preview') continue;
          const isContainer = node.type === 'class_declaration' || node.type === 'protocol_declaration';
          const kind = isContainer ? node.childForFieldName('declaration_kind')?.text : kinds[node.type];
          if (!kind) {
            diagnostics.push(`${source.path}:${node.startPosition.row + 1}: unsupported declaration-scope syntax ${node.type}; add an explicit documentation policy`);
            continue;
          }
          const modifiers = node.namedChildren.find(child => child.type === 'modifiers');
          const restricted = modifiers?.namedChildren.some(child => child.type === 'visibility_modifier' && /^(private|fileprivate)$/.test(child.text)) ?? false;
          const isStatic = (modifiers?.namedChildren.some(child => child.type === 'property_modifier' && /^(static|class)$/.test(child.text)) ?? false)
            || (kind === 'func' && node.children.some(child => child.type === 'class'));
          const override = modifiers?.namedChildren.some(child => child.text === 'override') ?? false;
          const exclusion = inheritedExclusion ?? (restricted ? 'private declaration' : override ? 'override' : undefined);
          const requirement = container?.kind === 'protocol';
          const header = signature(node, source.text, requirement);
          const doc = documentation(node, source.text);
          let names: Node[];
          if (kind === 'property') {
            names = node.childrenForFieldName('name').flatMap(pattern => pattern.descendantsOfType('simple_identifier'));
          } else if (kind === 'case') {
            names = node.childrenForFieldName('name');
          } else if (kind === 'operator') {
            names = node.namedChildren.filter(child => child.type === 'custom_operator');
            // Built-in operator tokens need not be named syntax nodes.
            if (!names.length) names = node.children.filter(child => !['modifiers', 'prefix', 'postfix', 'infix', 'operator', ':', 'simple_identifier'].includes(child.type));
          } else if (kind === 'subscript' || kind === 'deinit') {
            names = [node];
          } else {
            const name = node.childForFieldName('name');
            names = name ? [name] : [];
          }
          if (!names.length) {
            diagnostics.push(`${source.path}:${node.startPosition.row + 1}: cannot identify ${node.type}`);
            continue;
          }
          for (const nameNode of names) {
            const name = kind === 'subscript' || kind === 'deinit' ? kind : identifier(nameNode);
            const labels = node.namedChildren.filter(child => child.type === 'parameter').map(parameter => {
              const external = parameter.childForFieldName('external_name');
              const implicitUnlabelled = kind === 'subscript' || (kind === 'func' && nameNode.type !== 'simple_identifier');
              const label = external?.text ?? (implicitUnlabelled ? '_' : parameter.childForFieldName('name')?.text ?? '_');
              return label.replaceAll('`', '');
            });
            const qualified = container ? `${container.name}.${name}` : name;
            const containerId = `${source.path}:${node.startIndex}`;
            if (kind !== 'extension') declarations.push({
              file: source.path,
              line: node.startPosition.row + 1,
              column: node.startPosition.column + 1,
              kind, name, qualified,
              shape: memberShape(kind, name, labels, isStatic),
              container: container?.id,
              declaredContainer: isContainer ? containerId : undefined,
              signature: header, doc, exclusion,
            });
            if (isContainer) {
              const child: Container = {
                id: containerId,
                file: source.path,
                name: qualified,
                kind,
                parent: container?.id,
                inherits: node.namedChildren.filter(child => child.type === 'inheritance_specifier').map(child => identifier(child.childForFieldName('inherits_from')!)),
                restricted: restricted || (container?.restricted ?? false),
                signature: header,
              };
              containers.push(child);
              const body = node.childForFieldName('body');
              if (!body) diagnostics.push(`${source.path}:${node.startPosition.row + 1}: missing ${kind} body`);
              else walk(body, child, exclusion);
            }
          }
        }
      }
      walk(tree.rootNode);
    } finally {
      tree.delete();
    }
  }
  if (diagnostics.length) throw new Error(diagnostics.join('\n'));
  return { sources: includedSources, containers, declarations };
}
