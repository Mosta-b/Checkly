/// All UI texts in one place (French). Change here to translate the app.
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

  // Settings
  static const authorSection = 'Auteur';
  static const authorLabel = 'Nom et prénom de l\'inspecteur';
  static const authorHelp =
      'Ce nom est inscrit automatiquement dans chaque nouveau document.';
}
