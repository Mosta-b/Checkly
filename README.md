# Checkly

My personal, offline Flutter app to speed up filling HSE checklists at work.
I am the only user. Fill on the phone, print the official form, sign the paper,
then move it to the archive.

There is one checklist so far (generator set). Many more will come:
see [Adding a checklist](#adding-a-checklist).

## Get the app

GitHub builds and publishes a release only when I push a tag:

```bash
git tag v0.2.0
git push origin v0.2.0
```

Use a new tag name each time. Then open
[Releases](https://github.com/Mosta-b/Checkly/releases/latest), download
`checkly.apk` and install it.

**Warning:** each build is signed with a temporary key. Installing over an older
build may fail, and uninstalling first deletes all saved checklists.

To run from a computer:

```bash
flutter pub get
flutter run
```

## French spell check

The observation and comment boxes underline French spelling mistakes. On the phone:

1. Search Settings for **Spell checker**, turn it on and set its language to **French**.
2. Add French to your keyboard (for example Gboard).

It catches spelling, not all grammar, so read the form once before printing.

## Check my French

The **Vérifier le français** button under an observation or comment finds spelling
and grammar mistakes with [LanguageTool](https://languagetool.org). It needs
internet and sends that text to their servers
([privacy](https://languagetool.org/legal/privacy)). The rest of the app works offline.

## Adding a checklist

No Dart code is needed if the paper form has the same layout: sections of points
marked C / NC with an observation, a comment block and an inspector signature.
A different layout needs changes in the app and in
`lib/features/pdf_export/data/datasources/pdf_document_builder.dart`.

1. Create a file in `assets/templates/`, for example `extincteurs.json`.
2. Paste this and replace the example text with the wording of the paper form:

```json
{
  "id": "extincteurs",
  "title": "CONTROLE EXTINCTEURS",
  "code": "FORM-CODE",
  "revisionDate": "01/01/2027",
  "dateLabel": "Date d'inspection",
  "fields": [
    { "key": "lieu", "label": "Emplacement" }
  ],
  "sections": [
    {
      "title": "PARTIE SECURITE",
      "items": ["Goupille", "Manomètre"]
    }
  ],
  "commentLabel": "Observations et Commentaire :",
  "signatureLabel": "Nom et prénom de l'Inspecteur HSE",
  "visaLabel": "Visa",
  "quickNotes": ["RAS", "À remplacer"],
  "guide": {
    "Goupille": {
      "text": "The safety pin: in place and sealed.",
      "image": "assets/images/guide/goupille.jpg"
    }
  }
}
```

3. Put the pictures in `assets/images/guide/`.
4. Commit, push, then push a new tag to build the APK. The app finds the new file by itself.

Rules:

- `id` must be different in every file.
- A `guide` key must be **exactly** the title it explains (same spaces, dots and
  accents), otherwise long-press does nothing. `guide` is optional.
- A new picture folder must also be listed under `assets:` in `pubspec.yaml`.
- A JSON mistake (such as a missing or extra comma) stops **all** checklists from loading.
- **Do not add, remove or reorder points or sections in a checklist that already has
  saved documents.** Answers are stored by position, so old documents would show them
  on the wrong lines. Create a new file with a new `id` instead (and keep the old one).

## Code

Feature-first **clean architecture**: BLoC + GetIt + dartz, local SQLite.

### Structure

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

### Main flows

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
