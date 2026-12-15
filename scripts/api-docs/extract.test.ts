import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { after, test } from 'node:test';
import { createParser, verifyGrammar } from './grammar.ts';
import { extract, sourceExclusion } from './extract.ts';
import { applyPolicy, meaningfulDocumentation, missingDocumentation } from './policy.ts';

const parser = await createParser();
after(() => parser.delete());
function inspect(...texts: string[]) {
  return applyPolicy(extract(parser, texts.map((text, index) => ({ path: `Chronos/Fixture${index}.swift`, text }))));
}
function required(...texts: string[]): string[] {
  return inspect(...texts).declarations.filter(item => !item.exclusion).map(item => item.qualified);
}

test('inventories all declaration kinds, multi-bindings and enum cases; ignores executable scopes', () => {
  const inventory = inspect(`
    prefix operator +++
    typealias Global = Int
    protocol P {
      associatedtype Value
      var value: Value { get }
      func load(at index: Int)
      init(value: Value)
      subscript(index: Int) -> Value { get }
    }
    struct Box {
      var first = 1, second = 2
      let (left, right) = (1, 2)
      init() { struct Local {} }
      func work() { let local = 0; func nested() {} }
      var computed: Int { let local = 1; return local }
      var observed = 0 { didSet { let local = 1 } }
      subscript(_ i: Int) -> Int { get { 0 } set {} }
      enum Mode { case first, second(Int), third(label: String) }
    }
  `);
  assert.deepEqual(inventory.declarations.map(item => item.qualified), [
    '+++', 'Global', 'P', 'P.Value', 'P.value', 'P.load', 'P.init', 'P.subscript',
    'Box', 'Box.first', 'Box.second', 'Box.left', 'Box.right', 'Box.init', 'Box.work',
    'Box.computed', 'Box.observed', 'Box.subscript', 'Box.Mode', 'Box.Mode.first', 'Box.Mode.second', 'Box.Mode.third',
  ]);
  const signatures = inventory.declarations.map(item => item.signature).join('\n');
  assert.doesNotMatch(signatures, /let local|struct Local|func nested|return local|didSet|= 0|= 1|= 2/);
  assert.match(signatures, /typealias Global = Int/);
  assert.match(signatures, /var value: Value \{ get \}/);
});

test('private containers and extensions exclude descendants, not private(set)', () => {
  assert.deepEqual(required(`
    private struct Hidden { var exposed = 1; struct Nested { var value = 0 } }
    extension Hidden { func added() {} }
    struct Visible {
      private var secret = 0
      fileprivate func helper() {}
      private(set) var readable = 1
      @Published public private(set) var published = 1
      fileprivate(set) var count = 1
      struct Nested { var value = 1 }
      func run() { struct Local {} }
    }
    private extension Visible { var hidden: Int { 1 } }
    extension Visible { func extra() {} }
  `), ['Visible', 'Visible.readable', 'Visible.published', 'Visible.count', 'Visible.Nested', 'Visible.Nested.value', 'Visible.run', 'Visible.extra']);
});

test('conditional definitions keep their own visibility and preview exclusions in either order', () => {
  for (const excluded of ['private struct API { func hidden() {} }', 'struct API: PreviewProvider { static var previews: Int { 0 } }']) {
    const included = '/// The production API.\nstruct API { func undocumented() {} }';
    for (const definitions of [[excluded, included], [included, excluded]]) {
      const inventory = inspect(`#if DEBUG\n${definitions[0]}\n#else\n${definitions[1]}\n#endif`);
      assert.deepEqual(inventory.declarations.filter(item => !item.exclusion).map(item => item.qualified), ['API', 'API.undocumented']);
      assert.deepEqual(missingDocumentation(inventory).map(item => item.qualified), ['API.undocumented']);
    }
  }
});

test('file-local types and their extensions do not hide same-named APIs in other files', () => {
  const inventory = inspect(`
    private struct API { func hidden() {} }
    extension API { func hiddenExtension() {} }
  `, `
    /// The production API.
    struct API { func undocumented() {} }
    extension API { func extra() {} }
  `);
  assert.deepEqual(inventory.declarations.filter(item => !item.exclusion).map(item => item.qualified), ['API', 'API.undocumented', 'API.extra']);
  assert.deepEqual(missingDocumentation(inventory).map(item => item.qualified), ['API.undocumented', 'API.extra']);
});

test('ambiguous extension targets do not grant private or preview exclusions', () => {
  for (const excluded of ['private struct API {}', 'struct API: PreviewProvider {}']) {
    assert.deepEqual(required(`
      #if DEBUG
      ${excluded}
      #else
      struct API {}
      #endif
      extension API { func extra() {} }
    `), ['API', 'API.extra']);
  }
});

test('same-named conditional types do not share protocol conformances or nested exclusions', () => {
  assert.deepEqual(required(`
    protocol P { func run() }
    #if DEBUG
    private struct API: P { func run() {}; struct Nested {} }
    #else
    struct API { func run() {}; struct Nested { func own() {} } }
    #endif
  `), ['P', 'P.run', 'API', 'API.run', 'API.Nested', 'API.Nested.own']);
  assert.deepEqual(required(`
    #if DEBUG
    protocol P { func run() }
    #else
    protocol P { func other() }
    #endif
    struct API: P { func run() {}; func other() {} }
  `), ['P', 'P.run', 'P', 'P.other', 'API', 'API.run', 'API.other']);
});

test('escaped protocol, qualified type and extension names normalize consistently', () => {
  const inventory = inspect(`
    /// Executes an operation.
    protocol \`default\` {
      /// Executes the operation.
      func run()
    }
    /// Implements the operation.
    struct API: \`default\` { func run() {} }
    extension \`default\` { func run() {} }
    /// Groups operations.
    struct \`switch\` {
      /// Executes a nested operation.
      protocol \`case\` {
        /// Executes the nested operation.
        func nested()
      }
    }
    /// Implements the nested operation.
    struct Nested: \`switch\`.\`case\` { func nested() {} }
  `);
  assert.deepEqual(missingDocumentation(inventory), []);
  assert.deepEqual(inventory.declarations.filter(item => !item.exclusion).map(item => item.qualified), ['default', 'default.run', 'API', 'switch', 'switch.case', 'switch.case.nested', 'Nested']);
});

test('framework witnesses require the right conformance, labels and staticness', () => {
  const inventory = inspect(`
    struct Screen: View {
      var body: some View { EmptyView() }
      static var body = 1
      var id = 2
      func body(extra: Int) {}
    }
    struct Plain { var body = 0; var id = 0; func makeBody(configuration: Int) {} }
    struct Style: LabelStyle {
      func makeBody(configuration: Configuration) -> some View { EmptyView() }
      func makeBody(other: Int) {}
    }
    struct Modifier: ViewModifier { func body(content: Content) -> some View { content } }
    struct Bridge: UIViewRepresentable {
      func makeUIView(context: Context) -> UIView { UIView() }
      func updateUIView(_ uiView: UIView, context: Context) {}
      static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {}
      func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIView, context: Context) -> CGSize? { nil }
      func updateUIView(extra: Int) {}
    }
    class Controller {
      override func inherited() {}
      func own() {}
    }
  `);
  assert.deepEqual(inventory.declarations.filter(item => !item.exclusion).map(item => item.qualified), [
    'Screen', 'Screen.body', 'Screen.id', 'Screen.body', 'Plain', 'Plain.body', 'Plain.id', 'Plain.makeBody',
    'Style', 'Style.makeBody', 'Modifier', 'Bridge', 'Bridge.updateUIView', 'Controller', 'Controller.own',
  ]);
});

test('local protocol requirements remain obligations; inherited witnesses and defaults are contextual', () => {
  const inventory = inspect(`
    protocol Base: Identifiable {
      associatedtype Value
      func fetch(_ value: Int, from source: String)
      static var shared: Int { get }
      init(value: Int)
      subscript(index: Int) -> Value { get }
    }
    protocol Child: Base { var id: String { get }; func extra() }
    extension Child {
      func fetch(_ value: Int, from source: String) {}
      static var shared: Int { 1 }
      var id: String { "" }
      func helper() {}
    }
  `, `
    struct Model {
      typealias Value = Int
      func fetch(_ value: Int, from source: String) {}
      func fetch(other value: Int, from source: String) {}
      static func fetch(_ value: Int, from source: String) {}
      var shared: Int { 1 }
      static var shared: Int { 1 }
      init(value: Int) {}
      init(other: Int) {}
      subscript(index: Int) -> Int { 1 }
      var id = ""
      func extra() {}
    }
    extension Model: Child {}
    struct Unrelated { func fetch(_ value: Int, from source: String) {} }
  `);
  assert.deepEqual(inventory.declarations.filter(item => !item.exclusion).map(item => item.qualified), [
    'Base', 'Base.Value', 'Base.fetch', 'Base.shared', 'Base.init', 'Base.subscript',
    'Child', 'Child.id', 'Child.extra', 'Child.helper',
    'Model', 'Model.fetch', 'Model.fetch', 'Model.shared', 'Model.init', 'Unrelated', 'Unrelated.fetch',
  ]);
});

test('nested local protocol lookup does not conflate unrelated names', () => {
  assert.deepEqual(required(`
    struct First { protocol P { func one() }; struct Impl: P { func one() {} } }
    struct Second { protocol P { func two() }; struct Impl: P { func one() {} } }
  `), ['First', 'First.P', 'First.P.one', 'First.Impl', 'Second', 'Second.P', 'Second.P.two', 'Second.Impl', 'Second.Impl.one']);
});

test('class methods satisfy static requirements and escaped labels normalize', () => {
  assert.deepEqual(required(`
    protocol P { static func make(); func run(\`default\`: Int); func 🐼(value: Int) }
    class C: P {
      class func make() {}
      func run(default value: Int) {}
      func 🐼(value: Int) {}
      func make() {}
    }
  `), ['P', 'P.make', 'P.run', 'P.🐼', 'C', 'C.make']);
});

test('framework inheritance covers comparison, collection and Foundation coding witnesses', () => {
  assert.deepEqual(required(`
    protocol Storable: NSSecureCoding, NSCopying {}
    struct Stored: Storable {
      static var supportsSecureCoding = true
      init?(coder: NSCoder) {}
      func encode(with coder: NSCoder) {}
      func copy(with zone: NSZone?) -> Any { self }
      init(value: Int) {}
    }
    struct List: RandomAccessCollection, Comparable, CustomStringConvertible {
      typealias Index = Int
      typealias Element = String
      var startIndex = 0
      var endIndex = 1
      var description = ""
      subscript(position: Int) -> String { "" }
      func index(after i: Int) -> Int { i + 1 }
      func index(before i: Int) -> Int { i - 1 }
      static func < (lhs: Self, rhs: Self) -> Bool { true }
      static func == (lhs: Self, rhs: Self) -> Bool { true }
      var custom = 0
    }
  `), ['Storable', 'Stored', 'Stored.init', 'List', 'List.custom']);
});

test('preview subtrees, extensions and helper files are excluded without hiding sample data', () => {
  assert.deepEqual(required(`
    struct Production { var preview = 1 }
    struct Demo: PreviewProvider { static var previews: some View { EmptyView() }; struct Nested {} }
    extension Demo { var extra: Int { 1 } }
    extension PreviewProvider { static var context: Int { 1 } }
    #Preview { struct Local {}; Production() }
    #if DEBUG
    struct DebugOnly {}
    #endif
  `), ['Production', 'Production.preview', 'DebugOnly']);
  assert.equal(sourceExclusion('Chronos/Models/Project+CoreDataClass.swift'), undefined);
  assert.equal(sourceExclusion('Chronos/SampleData.swift'), undefined);
  assert.equal(sourceExclusion('Chronos/Models/Generated.swift'), undefined);
  assert.equal(sourceExclusion('Chronos/Models/Foo+Generated.swift'), 'generated source');
  assert.equal(sourceExclusion('ChronosTests/Fixture.swift'), 'test source');
  assert.equal(sourceExclusion('Chronos/Controllers/PreviewProvider+moc.swift'), 'preview helper');
});

test('excluded generated, test and preview-helper files are not parsed or inventoried', () => {
  const sources = [
    'Chronos/Models/Assets+Generated.swift',
    'ChronosTests/Fixture.swift',
    'Chronos/Controllers/PreviewProvider+sample.swift',
  ].map(path => ({ path, text: 'unsupported generated syntax {' }));
  assert.deepEqual(extract(parser, sources), { sources: [], containers: [], declarations: [] });
});

test('line and block documentation attach across attributes; ordinary comments and placeholders do not count', () => {
  const inventory = inspect(`
    /// First sentence.
    ///
    /// More detail.
    @MainActor
    public struct Documented {
      /**
       * Gets a useful value.
       *
       * More detail.
       */
      @available(*, deprecated)
      var value: Int { 1 }
      /// Undocumented.
      var placeholder = 0
      /// - Todo: Document.
      func pending() {}
      ///
      func empty() {}
      // Ordinary comment.
      func ordinary() {}
    }
  `);
  assert.equal(inventory.declarations[0].doc, 'First sentence.\n\nMore detail.');
  assert.equal(inventory.declarations[1].doc, 'Gets a useful value.\n\nMore detail.');
  assert.deepEqual(missingDocumentation(inventory).map(item => item.qualified), ['Documented.placeholder', 'Documented.pending', 'Documented.empty', 'Documented.ordinary']);
  for (const placeholder of ['', '   ', 'Undocumented.', 'TODO', 'TODO: add documentation', 'TBD.', '- Todo: Document.', 'Not documented yet.', '***']) assert.equal(meaningfulDocumentation(placeholder), false, placeholder);
});

test('documentation inside leading attributes/modifiers attaches without leaking into signatures', () => {
  const inventory = inspect(`
    @MainActor
    /// A main-actor type.
    struct S {
      @available(*, deprecated)
      /** A method. */
      class func f() {}
    }
  `);
  assert.deepEqual(inventory.declarations.map(item => item.doc), ['A main-actor type.', 'A method.']);
  assert.doesNotMatch(inventory.declarations.map(item => item.signature).join('\n'), /A main-actor type|A method/);
});

test('enum associated-value defaults do not leak bodies or affect signatures', () => {
  const first = inspect('enum E { case value(callback: () -> Int = { return 42 }, next: Int = 2) }');
  const second = inspect('enum E { case value(callback: () -> Int = { return 99 }, next: Int = 3) }');
  assert.equal(first.declarations[1].signature, 'case value(callback: () -> Int, next: Int)');
  assert.equal(first.declarations[1].signature, second.declarations[1].signature);
});

test('Unicode offsets and complex defaults preserve signatures without implementation bodies', () => {
  const inventory = inspect(`
    /// An emoji 🐼 before the declaration.
    struct Café {
      /// Calls the closure.
      func apply<T>(_ value: T, action: () -> Int = { return 99 }) -> T where T: Equatable { return value }
      /// Holds a closure.
      var callback: () -> Int = { return 42 }
    }
  `);
  assert.equal(inventory.declarations[0].name, 'Café');
  assert.equal(inventory.declarations[1].signature, 'func apply<T>(_ value: T, action: () -> Int) -> T where T: Equatable');
  assert.equal(inventory.declarations[2].signature, 'var callback: () -> Int');
  assert.doesNotMatch(inventory.declarations.map(item => item.signature).join('\n'), /return|42|99/);
});

test('all parse errors are actionable, including inside excluded declarations', () => {
  assert.throws(() => inspect('struct Broken { var value: }', 'private struct Hidden { func bad( }'), error => {
    assert.ok(error instanceof Error);
    assert.match(error.message, /Chronos\/Fixture0.swift:1:\d+: Swift syntax/);
    assert.match(error.message, /Chronos\/Fixture1.swift:1:\d+: Swift syntax/);
    return true;
  });
  assert.throws(() => inspect('struct Missing {'), /Swift syntax/);
  assert.throws(() => inspect('#UnknownMacro {}'), /unsupported declaration-scope syntax macro_invocation/);
});

test('unbalanced or misordered conditional directives are syntax errors', () => {
  for (const text of ['#if DEBUG\nstruct S {}', '#endif', '#if DEBUG\n#else\n#else\n#endif', '#if DEBUG\n#else\n#elseif os(Linux)\n#endif']) {
    assert.throws(() => inspect(text), /Swift syntax .*#(?:if|else|elseif|endif)/);
  }
  assert.doesNotThrow(() => inspect('#if DEBUG\n#if os(Linux)\nstruct S {}\n#endif\n#elseif os(macOS)\nstruct T {}\n#else\nstruct U {}\n#endif'));
});

test('missing or corrupt cached grammar fails instead of downloading', async () => {
  assert.throws(() => verifyGrammar(new Uint8Array([1, 2, 3])), /checksum mismatch/);
  await assert.rejects(createParser('/nonexistent-swift-docs/tree-sitter-swift.wasm'), /docs-setup.sh/);
});

test('the pinned parser inventories every tracked Chronos Swift source without syntax errors', async () => {
  const root = fileURLToPath(new URL('../../', import.meta.url));
  const paths = execFileSync('git', ['ls-files', '-z', '--', 'Chronos/*.swift'], { cwd: root, encoding: 'utf8' }).split('\0').filter(Boolean).sort();
  assert.ok(paths.length > 0, 'The tracked-source smoke test must not pass vacuously');
  const sources = await Promise.all(paths.map(async path => ({ path, text: await readFile(`${root}/${path}`, 'utf8') })));
  const inventory = applyPolicy(extract(parser, sources));
  assert.equal(inventory.sources.length, paths.filter(path => !sourceExclusion(path)).length);
  assert.ok(inventory.declarations.some(item => item.file.endsWith('+CoreDataClass.swift') && !item.exclusion));
  assert.ok(inventory.declarations.some(item => item.file === 'Chronos/SampleData.swift' && !item.exclusion));
});
