import type { Container, Declaration, Inventory } from './extract.ts';

interface FrameworkProtocol {
  inherits?: string[];
  members?: string[];
}

// Shapes are scoped to a conformance, never global name exemptions.
// These are syntax-level matches: argument types and generic constraints are not resolved.
const frameworks: Record<string, FrameworkProtocol> = {
  View: { members: ['property body', 'typealias Body'] },
  App: { members: ['property body', 'typealias Body'] },
  Scene: { members: ['property body', 'typealias Body'] },
  ViewModifier: { members: ['func body(content:)', 'typealias Body'] },
  Shape: { inherits: ['View', 'Animatable'], members: ['func path(in:)', 'static property role', 'func sizeThatFits(_:)'] },
  InsettableShape: { inherits: ['Shape'], members: ['func inset(by:)', 'typealias InsetShape'] },
  Animatable: { members: ['property animatableData', 'typealias AnimatableData'] },
  Identifiable: { members: ['property id', 'typealias ID'] },
  Equatable: { members: ['static func ==(_:_:)'] },
  Comparable: { inherits: ['Equatable'], members: ['static func <(_:_:)', 'static func >(_:_:)', 'static func <=(_:_:)', 'static func >=(_:_:)'] },
  Hashable: { inherits: ['Equatable'], members: ['func hash(into:)', 'property hashValue'] },
  CustomStringConvertible: { members: ['property description'] },
  CustomDebugStringConvertible: { members: ['property debugDescription'] },
  RawRepresentable: { members: ['property rawValue', 'init(rawValue:)', 'typealias RawValue'] },
  CaseIterable: { members: ['static property allCases', 'typealias AllCases'] },
  Encodable: { members: ['func encode(to:)'] },
  Decodable: { members: ['init(from:)'] },
  Codable: { inherits: ['Encodable', 'Decodable'] },
  IteratorProtocol: { members: ['func next()', 'typealias Element'] },
  Sequence: { members: ['func makeIterator()', 'property underestimatedCount', 'typealias Element', 'typealias Iterator'] },
  Collection: { inherits: ['Sequence'], members: ['property startIndex', 'property endIndex', 'property indices', 'property count', 'property isEmpty', 'subscript(_:)', 'func index(after:)', 'func formIndex(after:)', 'func index(_:offsetBy:)', 'func index(_:offsetBy:limitedBy:)', 'func distance(from:to:)', 'typealias Index', 'typealias Indices', 'typealias SubSequence'] },
  BidirectionalCollection: { inherits: ['Collection'], members: ['func index(before:)', 'func formIndex(before:)'] },
  RandomAccessCollection: { inherits: ['BidirectionalCollection'] },
  MutableCollection: { inherits: ['Collection'] },
  RangeReplaceableCollection: { inherits: ['Collection'], members: ['init()', 'func replaceSubrange(_:with:)'] },
  ObservableObject: { members: ['property objectWillChange', 'typealias ObjectWillChangePublisher'] },
  NSCopying: { members: ['func copy(with:)'] },
  NSMutableCopying: { members: ['func mutableCopy(with:)'] },
  NSCoding: { members: ['init(coder:)', 'func encode(with:)'] },
  NSSecureCoding: { inherits: ['NSCoding'], members: ['static property supportsSecureCoding'] },
  LocalizedError: { members: ['property errorDescription', 'property failureReason', 'property recoverySuggestion', 'property helpAnchor'] },
  UIAdaptivePresentationControllerDelegate: { members: ['func adaptivePresentationStyle(for:)', 'func adaptivePresentationStyle(for:traitCollection:)', 'func presentationControllerWillDismiss(_:)', 'func presentationControllerDidDismiss(_:)', 'func presentationControllerShouldDismiss(_:)', 'func presentationControllerDidAttemptToDismiss(_:)'] },
  UIPopoverPresentationControllerDelegate: { inherits: ['UIAdaptivePresentationControllerDelegate'] },
};

for (const style of ['ButtonStyle', 'LabelStyle', 'ProgressViewStyle', 'ToggleStyle', 'TextFieldStyle', 'GroupBoxStyle', 'MenuStyle', 'PrimitiveButtonStyle']) {
  frameworks[style] = { members: ['func makeBody(configuration:)', 'typealias Body'] };
}
for (const [view, label] of [['UIView', 'uiView'], ['UIViewController', 'uiViewController'], ['NSView', 'nsView'], ['NSViewController', 'nsViewController']]) {
  frameworks[`${view}Representable`] = {
    members: [`func make${view}(context:)`, `func update${view}(_:context:)`, `static func dismantle${view}(_:coordinator:)`, `func sizeThatFits(_:${label}:context:)`, 'func makeCoordinator()', 'typealias Coordinator', `typealias ${view}Type`],
  };
}

/** Reject empty comments and stock placeholders without guessing documentation quality. */
export function meaningfulDocumentation(doc: string): boolean {
  const lines = doc.split('\n').map(line => line.trim()).filter(Boolean);
  return lines.some(line => {
    const plain = line.replace(/^[\s*#\->]+/, '').trim();
    if (/^(?:undocumented|todo|tbd|fixme|placeholder)\b/i.test(plain)) return false;
    return /[\p{L}\p{N}]/u.test(plain) && !/^(?:documentation (?:pending|needed)|not (?:yet )?documented(?: yet)?|document(?:\s+(?:this|me))?)[.!?\s]*$/i.test(plain);
  });
}

/** Resolve all local requirements before deciding which declarations need comments. */
export function applyPolicy(inventory: Inventory): Inventory {
  const byId = new Map(inventory.containers.map(container => [container.id, container]));
  const byName = new Map<string, Container[]>();
  for (const container of inventory.containers) {
    const entries = byName.get(container.name) ?? [];
    entries.push(container);
    byName.set(container.name, entries);
  }
  // Local identities stay distinct; strings represent types outside the inventory.
  type Reference = Container | string;
  function definitions(name: string, context: Container): Container[] {
    const nominal = (byName.get(name) ?? []).filter(item => item.kind !== 'extension');
    const sameFile = nominal.filter(item => item.file === context.file);
    // File-local names shadow module-level names, but conditional duplicates remain ambiguous.
    return sameFile.some(item => item.restricted) ? sameFile : nominal.filter(item => !item.restricted);
  }
  function target(name: string, context: Container): Reference | undefined {
    const candidates = definitions(name, context);
    // Ambiguous names must not grant an exclusion from any possible definition.
    return candidates.length ? (candidates.length === 1 ? candidates[0] : undefined) : name;
  }
  function resolve(name: string, context: Container): Reference | undefined {
    const parts = context.name.split('.');
    parts.pop();
    while (parts.length) {
      const candidate = [...parts, name].join('.');
      if (definitions(candidate, context).length) return target(candidate, context);
      parts.pop();
    }
    return target(name, context);
  }
  function frameworkName(name: string): string {
    // Only strip known framework modules, not arbitrary local namespaces.
    return name.replace(/^(Swift|SwiftUI|Foundation|UIKit|AppKit)\./, '');
  }
  const extensionTargets = new Map<string, Reference>();
  const extensions = new Map<Reference, Container[]>();
  for (const container of inventory.containers.filter(item => item.kind === 'extension')) {
    const extended = target(container.name, container);
    if (extended === undefined) continue;
    extensionTargets.set(container.id, extended);
    extensions.set(extended, [...(extensions.get(extended) ?? []), container]);
  }
  function closure(reference: Reference, seen = new Set<Reference>()): Set<Reference> {
    if (seen.has(reference)) return seen;
    seen.add(reference);
    const inherited = typeof reference === 'string'
      ? [...(frameworks[frameworkName(reference)]?.inherits ?? [])]
      : reference.inherits.map(parent => resolve(parent, reference));
    if (typeof reference !== 'string' && reference.kind === 'extension') inherited.push(extensionTargets.get(reference.id));
    inherited.push(...(extensions.get(reference) ?? []));
    for (const parent of inherited) if (parent !== undefined) closure(parent, seen);
    return seen;
  }
  const relationships = new Map(inventory.containers.map(container => [container.id, closure(container)]));
  const requirements = new Map<string, Set<string>>();
  for (const declaration of inventory.declarations) {
    const parent = declaration.container ? byId.get(declaration.container) : undefined;
    if (parent?.kind === 'protocol') {
      const shapes = requirements.get(parent.id) ?? new Set<string>();
      shapes.add(declaration.shape);
      requirements.set(parent.id, shapes);
    }
  }
  function contextExclusion(container: Container): string | undefined {
    if (container.restricted) return 'private container';
    const references = relationships.get(container.id)!;
    if ([...references].some(item => typeof item === 'string' && frameworkName(item) === 'PreviewProvider')) return 'preview container';
    const extended = extensionTargets.get(container.id);
    if (extended && typeof extended !== 'string') {
      const exclusion = contextExclusion(extended);
      if (exclusion) return exclusion;
    }
    const parent = container.parent ? byId.get(container.parent) : undefined;
    if (parent) return contextExclusion(parent);
  }
  function witness(declaration: Declaration, parent: Container): string | undefined {
    for (const reference of relationships.get(parent.id) ?? []) {
      if (typeof reference !== 'string') {
        if (requirements.get(reference.id)?.has(declaration.shape)) return `local protocol witness (${reference.name})`;
      } else if (frameworks[frameworkName(reference)]?.members?.includes(declaration.shape)) return `framework witness (${reference})`;
    }
  }
  const declarations = inventory.declarations.map(declaration => {
    let exclusion = declaration.exclusion;
    const parent = declaration.container ? byId.get(declaration.container) : undefined;
    const own = declaration.declaredContainer ? byId.get(declaration.declaredContainer) : undefined;
    if (!exclusion && own) exclusion = contextExclusion(own);
    if (!exclusion && parent) {
      exclusion = contextExclusion(parent);
      // Explicit requirements stay documented even when inherited from another protocol.
      if (!exclusion && parent.kind !== 'protocol') exclusion = witness(declaration, parent);
    }
    return { ...declaration, exclusion };
  });
  return { ...inventory, declarations };
}

/** List every required declaration whose comment needs manual backfill. */
export function missingDocumentation(inventory: Inventory): Declaration[] {
  return inventory.declarations.filter(declaration => !declaration.exclusion && !meaningfulDocumentation(declaration.doc));
}

/** Format source-linked diagnostics without stopping at the first missing comment. */
export function coverageDiagnostics(inventory: Inventory): string[] {
  return missingDocumentation(inventory).map(declaration => `${declaration.file}:${declaration.line}: ${declaration.qualified} [${declaration.shape}]: missing meaningful documentation`);
}
