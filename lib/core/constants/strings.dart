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

  // Photos
  static const photosSection = 'Photos';
  static const photosEmptyNote = 'Emplacements prêts. Ajoutez les photos plus tard.';
  static const photoLabel = 'Photo';
  static const photosHelp =
      'Photos du site : preuve visuelle des points de contrôle. Les emplacements sont vides pour l\'instant.';
  static const photoSlotHelp =
      'Emplacement pour une photo du site. La photo sera ajoutée plus tard.';

  // Long-press help
  static const helpHint = 'Appui long sur un élément pour voir l\'aide.';
  static const helpNewTab = 'Nouveau : créer une checklist à partir d\'un modèle.';
  static const helpPendingTab =
      'À signer : documents non imprimés, puis documents imprimés en attente de signature.';
  static const helpArchiveTab = 'Archive : documents signés.';
  static const helpSettingsTab = 'Réglages : votre nom d\'inspecteur.';
  static const helpTemplate =
      'Touchez une checklist pour la remplir. Appui long : cette aide.';
  static const helpDate = 'Date de l\'inspection. Touchez pour la changer.';
  static const helpInspector =
      'Nom de l\'inspecteur. Touchez pour le changer, ou définissez-le dans Réglages.';
  static const helpField = 'Champ du document. Touchez pour écrire.';
  static const helpItem =
      'Point de contrôle. Choisissez C (conforme) ou NC (non conforme). Appui long : cette aide.';
  static const helpC = 'C = conforme. Le point de contrôle est respecté.';
  static const helpNc =
      'NC = non conforme. Le point de contrôle ne va pas. Ajoutez une observation.';
  static const helpObservation =
      'Observation : note libre sur ce point. Exemple : la cause de la non-conformité.';
  static const helpQuickNote =
      'Touchez pour ajouter cette phrase à l\'observation.';
  static const helpAllOk = 'Met tous les points de cette section en C.';
  static const helpComment = 'Commentaire général pour tout le document.';
  static const helpProgress =
      'Progression : nombre de points remplis sur le total.';
  static const helpPrint =
      'Imprime le document en PDF. Après l\'impression, le document passe dans « À signer ».';
  static const helpShare = 'Partage le PDF (email, WhatsApp…).';
  static const helpMenu = 'Menu : partager le PDF.';
  static const helpSign =
      'Marque le document comme signé. Il passe dans Archive.';
  static const helpStatus =
      'État du document : non imprimé, imprimé (à signer) ou signé.';
  static const helpOpen = 'Touchez pour ouvrir et modifier le document.';
  static const helpSearch =
      'Recherche par date, modèle, N° ou champ du document.';
  static const helpEntryMenu =
      'Menu : annuler la signature ou supprimer le document.';
  static const helpAuthor =
      'Votre nom. Il est écrit automatiquement dans chaque nouveau document.';

  // Settings
  static const authorSection = 'Auteur';
  static const authorLabel = 'Nom et prénom de l\'inspecteur';
  static const authorHelp =
      'Ce nom est inscrit automatiquement dans chaque nouveau document.';
}
