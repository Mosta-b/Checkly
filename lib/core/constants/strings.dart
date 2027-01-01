/// All UI texts in one place (French; long-press help in English).
class Strings {
  static const appName = 'Checkly';

  // Tabs
  static const newTab = 'Nouveau';
  static const pendingTab = 'À signer';
  static const archiveTab = 'Archive';
  static const settingsTab = 'Réglages';

  // New tab
  static const chooseChecklist = 'Choisir une checklist';
  static const noTemplates = 'Aucun modèle trouvé dans assets/templates/';

  // Fill screen
  static const allOk = 'Tout C';
  static const observation = 'Observation';
  static const inspector = 'Inspecteur';
  static const inspectorMissing = 'Nom non défini';
  static const print = 'Imprimer';
  static const reprint = 'Réimprimer';
  static const sharePdf = 'Partager le PDF';
  static const done = 'Compléter';
  static const printAnyway = 'Imprimer quand même';
  static const cancel = 'Annuler';
  static const ok = 'OK';
  static const readOnlyBanner =
      'Document signé — lecture seule. Annulez la signature dans Archive pour le modifier.';
  static const printedNowPending = 'Imprimé — en attente de signature';
  static const completeBeforePrint = 'Voulez-vous compléter avant d\'imprimer ?';

  // Pending / archive
  static const notPrinted = 'Non imprimés';
  static const printedNotSigned = 'Imprimés, en attente de signature';
  static const nothingPending = 'Rien à signer. Tout est à jour ✔';
  static const nothingArchived = 'Archive vide';
  static const search = 'Rechercher (date, modèle, N°…)';
  static const markSigned = 'Signé';
  static const unsign = 'Annuler la signature';
  static const delete = 'Supprimer';
  static const deleteConfirm = 'Supprimer ce document définitivement ?';

  // Status
  static const statusDraft = 'Non imprimé';
  static const statusPrinted = 'Imprimé – à signer';
  static const statusSigned = 'Signé';

  // French check
  static const checkFrench = 'Vérifier le français';
  static const noMistakes = 'Aucune faute trouvée';
  static const grammarCredit =
      'Le texte est envoyé à LanguageTool pour vérification : https://languagetool.org';

  // Guide
  static const photoSoon = 'Photo to be added';

  // Long-press help
  static const helpHint = 'Long-press a title to see its explanation and photo.';
  static const helpNewTab = 'New: create a checklist from a template.';
  static const helpPendingTab =
      'To sign: documents not printed, then printed documents waiting for a signature.';
  static const helpArchiveTab = 'Archive: signed documents.';
  static const helpSettingsTab = 'Settings: your inspector name.';
  static const helpTemplate =
      'Tap a checklist to fill it. Long-press: this help.';
  static const helpDate = 'Inspection date. Tap to change it.';
  static const helpInspector =
      'Inspector\'s name. Tap to change it, or set it in Settings.';
  static const helpC = 'C = compliant. The check point is met.';
  static const helpNc =
      'NC = non-compliant. Something is wrong with this point. Add an observation.';
  static const helpObservation =
      'Observation: a free note on this point, for example the cause of the problem.';
  static const helpQuickNote =
      'Tap to add this phrase to the observation.';
  static const helpAllOk = 'Marks every point in this section as C.';
  static const helpProgress =
      'Progress: points filled out of the total.';
  static const helpPrint =
      'Prints the document as a PDF. After printing, it moves to "À signer".';
  static const helpShare = 'Shares the PDF (email, WhatsApp…).';
  static const helpMenu = 'Menu: share the PDF.';
  static const helpSign =
      'Marks the document as signed. It moves to "Archive".';
  static const helpStatus =
      'Document status: not printed, printed (to sign) or signed.';
  static const helpOpen = 'Tap to open and edit the document.';
  static const helpSearch =
      'Search by date, template, number or document field.';
  static const helpEntryMenu =
      'Menu: cancel the signature or delete the document.';
  static const helpAuthor =
      'Your name. It is filled in automatically on each new document.';

  // Settings
  static const authorSection = 'Auteur';
  static const authorLabel = 'Nom et prénom de l\'inspecteur';
  static const authorHelp =
      'Ce nom est inscrit automatiquement dans chaque nouveau document.';
}
