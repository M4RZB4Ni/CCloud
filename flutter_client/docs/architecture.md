# Flutter client architecture

Start at [main.dart](../lib/main.dart). It calls [composeApp](../lib/app/composition_root.dart)
once. Without a catalog source the home route renders the CCloud mark and
makes no catalog request. No provider, device storage or media access is
configured. The only sample records live in [test/fixtures](../test/fixtures/).

## Where code belongs

Organize features under `lib/features/<feature>/`. Create a layer when it has a
job. Keep code shared by multiple features in `lib/core/` under the same layer
rules. Features never import one another, and core never imports a feature.

| Layer | Responsibility | Allowed local dependencies |
| --- | --- | --- |
| domain | Pure Dart entities and contracts that describe what a feature needs | domain |
| data | Data sources, DTO validation, mapping and repository implementations | domain, data |
| application | Cubit state and coordination | domain, application |
| presentation | Pages, widgets, layout and user-facing messages | domain, application, presentation |
| app | Composition, router and ownership of dependencies | all layers |

The app chooses implementations. Widgets consume Cubit state. Cubits take
repository contracts through their constructors. Add a use case when it owns
a reusable business rule or coordinates operations. A single repository call
stays in the Cubit.

## Example request from route to rendered title

Run `flutter test test/widget_test.dart` from `flutter_client/` to exercise this
flow without provider access. The test injects a synthetic source through the
same composition root the application uses.

1. `composeApp(catalogSource: source)` provides a `CatalogRepositoryImpl`
   under its `CatalogRepository` interface. The caller owns the source.
2. [The router](../lib/app/routing/app_router.dart) maps `/` to the catalog
   when a repository is present. A route-scoped `BlocProvider` creates
   `CatalogCubit` and starts one load. Unknown paths return to `/`.
3. [The Cubit](../lib/features/catalog/application/catalog_cubit.dart) emits
   loading and calls the repository. Overlapping calls are ignored.
4. The fixture decodes records into `CatalogItemDto`. Its sample
   `id`, `title` and `kind` fields are an internal example. The provider's
   wire schema remains unverified. The mapper trims IDs and titles, rejects
   blank or oversized values and maps only known media kinds. The current
   bounds of 256 and 512 code units respectively are defensive limits for
   this example. Revisit them against the authorized provider contract.
5. The repository returns an immutable batch of `MediaSummary` values, shared
   with the search contract. A malformed record rejects the batch as
   `Failure.invalidData`. Other source exceptions map to `Failure.unavailable`.
   Raw messages, URLs and payloads stay out of the state.
6. [CatalogPage](../lib/features/catalog/presentation/catalog_page.dart) renders
   a progress indicator, an empty message, titles or a sanitized failure with
   retry. In the success test the title is “Paper Moons”. Resizing keeps the
   router and Cubit alive. Removing the route closes the Cubit, which ignores
   late results. The app disposes the router.

## Extending the client

- **Catalog and search** share a media summary. Implement each repository
  against its own source contract. Add paging or query coordination when
  those requests exist. Keep HTTP clients, credentials and response formats
  outside the domain.
- **Playback** opens an authorized source through `PlaybackAdapter`. The
  owner disposes its `PlaybackSession`. Browser media objects stay inside
  the implementation.
- **Downloads** request a platform handoff through `DownloadAdapter`.
  Acceptance of a request does not establish that a file was saved.
- **Preferences** use a device-local `PreferenceStore` behind a future
  repository. A missing setting returns a successful null value. Keep
  account credentials and private media URLs out of this store.

These platform contracts have no live implementations yet. Place future
browser code under `features/<feature>/data/adapters/web/` and select it at
the app boundary. Validate authorized HTTPS destinations before use. Never
pass a browser type through the interface. See the [security policy](../../SECURITY.md).

Keep navigation in `app/routing/`. Reuse `ContentFrame` for safe areas and
constraint-based padding, `AppTokens` for visual values, and `FailureView`
for user-facing presentation of failure categories. The compact inset below
360 logical pixels is a spacing choice, independent of future navigation
breakpoints.

## Enforcing the boundaries

[The architecture test](../test/architecture/dependencies_test.dart) parses
Dart directives in `lib/` and checks relative and package paths, exports,
conditional branches and part directives. Run `flutter test test/architecture`
on the host or use the full [verification commands](../README.md#verify).
New external packages require an explicit layer decision in this test.

Reviewers should also check who owns resources, whether failures contain
sensitive details, and whether an abstraction carries platform assumptions.
Static import checks cannot prove those properties.
