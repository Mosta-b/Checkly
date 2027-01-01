# Checkly (offline Flutter app)

Fill HSE checklists fast on the phone, print the official form with the answers
typed in, sign the paper, then move it to the archive.

Feature-first **clean architecture**: BLoC + GetIt + dartz, local SQLite.

## First run

This folder contains `lib/`, `assets/` and `pubspec.yaml` only. Generate the
platform folders once, then run:

```bash
cd checkly
flutter create --platforms=android,windows --project-name checkly .
rm -f test/widget_test.dart      # the generated sample test no longer matches
flutter pub get
flutter analyze                  # fix anything the compiler flags
flutter run
```

## Structure

```
lib/
├── main.dart                     # desktop sqlite init, DI init, runApp
├── app.dart                      # MultiBlocProvider (Templates, Entries) + MaterialApp
├── injection_container.dart      # GetIt: one section per feature
├── core/
│   ├── error/                    # Failure (domain) / Exception (data)
│   ├── usecase/                  # UseCase<T, Params>, NoParams
│   ├── constants/strings.dart    # all UI texts (French)
│   └── util/format.dart
└── features/
    ├── checklist_templates/      # reads assets/templates/*.json
    ├── entries/                  # filled checklists: fill, pending, archive
    ├── pdf_export/               # builds the official PDF, print, share
    ├── settings/                 # author name
    └── home/                     # bottom navigation shell
```

Every feature (except `home`) follows `domain/` → `data/` → `presentation/`:

| Layer | Contains | May import |
|-------|----------|------------|
| domain | entities, repository contracts, use cases (`Either<Failure, T>`) | other domain code, equatable, dartz |
| data | models, data sources (throw Exceptions), repository impls (return Failures) | domain |
| presentation | BLoCs (event/state parts), pages, widgets | domain, other presentation |

Dependency direction between features: `pdf_export` → `entries`,
`checklist_templates`. `entries/domain` imports no other feature.

## Main flows

- **Templates**: `TemplatesBloc` loads every JSON in `assets/templates/` once at start.
- **Entries list**: `EntryRepository.watchEntries()` is a stream that re-emits after every
  save/delete. `EntriesBloc` subscribes, so the "À signer" list, the badge count and the
  archive update by themselves, whoever saved.
- **Fill**: `FillBloc` applies every tap immediately and autosaves 500 ms later (and on
  close). Editing a printed document flips it back to "Non imprimé" (paper no longer
  matches). Signed documents are read-only.
- **Print**: `PrintEntry` (pdf_export domain) builds the PDF, opens the system print
  dialog and, if the paper was really printed, saves status `printed`.

Status flow: `Non imprimé` → (print) → `Imprimé – à signer` → (Signé) → `Archive`.

## Adding a new checklist

Copy `assets/templates/groupe_electrogene.json`, change title, code, revision date,
sections and items (keep the official wording exactly). No Dart change needed.

## Not verified yet

The code was written without being able to compile it (no Flutter SDK in the
authoring environment). A static script checked that all imports, `part` files,
string keys and asset paths resolve and that the layer rules hold, but expect to fix a
few analyzer messages on first run, and compare the printed PDF with the paper form.
