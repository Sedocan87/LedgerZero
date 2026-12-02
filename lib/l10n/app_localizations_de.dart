// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get budget => 'Budget';

  @override
  String get home => 'Startseite';

  @override
  String get accounts => 'Konten';

  @override
  String get transactions => 'Transaktionen';

  @override
  String get reports => 'Berichte';

  @override
  String get toBeBudgeted => 'Zu budgetieren';

  @override
  String get totalIncome => 'Einnahmen gesamt';

  @override
  String get totalSpending => 'Gesamtausgaben';

  @override
  String get recentTransactions => 'Letzte Transaktionen';

  @override
  String get noRecentTransactions => 'Noch keine Transaktionen';

  @override
  String get addTransaction => 'Transaktion hinzufügen';

  @override
  String get editTransaction => 'Transaktion bearbeiten';

  @override
  String get welcomeToLedgerZero => 'Willkommen bei LedgerZero';

  @override
  String get createFirstAccountMessage =>
      'Legen Sie Ihr erstes Konto an, um mit dem Budgetieren zu beginnen.';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get accountDetails => 'Kontodetails';

  @override
  String get loading => 'Wird geladen …';

  @override
  String get error => 'Fehler';

  @override
  String get warning => 'Warnung';

  @override
  String get accountNotFound => 'Konto nicht gefunden';

  @override
  String get noTransactions => 'Keine Transaktionen';

  @override
  String get unknownPayee => 'Unbekannter Empfänger';

  @override
  String get balanceTrend => 'Saldoverlauf';

  @override
  String get noTransactionsTrend =>
      'Noch keine Transaktionen für einen Verlauf';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get closeAccount => 'Konto schließen';

  @override
  String get reopenAccount => 'Konto wieder öffnen';

  @override
  String get reconcileAccount => 'Konto abgleichen';

  @override
  String get exportToCsv => 'Als CSV exportieren';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get enterActualBalance => 'Tatsächlichen Saldo eingeben';

  @override
  String get discrepancyFound => 'Abweichung gefunden';

  @override
  String discrepancyMessage(String diff) {
    return 'Es gibt eine Differenz von $diff. Ausgleichsbuchung erstellen?';
  }

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get reconcile => 'Abgleichen';

  @override
  String get amount => 'Betrag';

  @override
  String get inflow => 'Einnahme';

  @override
  String get outflow => 'Ausgabe';

  @override
  String get payee => 'Empfänger';

  @override
  String get category => 'Kategorie';

  @override
  String get account => 'Konto';

  @override
  String get memo => 'Notiz';

  @override
  String get notes => 'Notizen';

  @override
  String get date => 'Datum';

  @override
  String get cleared => 'Gebucht';

  @override
  String get uncleared => 'Offen';

  @override
  String get save => 'Speichern';

  @override
  String get saveAndAddAnother => 'Speichern & Weiter';

  @override
  String get transfer => 'Umbuchung';

  @override
  String get split => 'Aufteilen';

  @override
  String get recurring => 'Wiederkehrend';

  @override
  String get invalidAmount => 'Bitte geben Sie einen gültigen Betrag ein';

  @override
  String get selectAccount => 'Bitte wählen Sie ein Konto';

  @override
  String get transactionSaved => 'Transaktion gespeichert';

  @override
  String get toAccount => 'Auf Konto';

  @override
  String get frequency => 'Häufigkeit';

  @override
  String get daily => 'Täglich';

  @override
  String get weekly => 'Wöchentlich';

  @override
  String get monthly => 'Monatlich';

  @override
  String get yearly => 'Jährlich';

  @override
  String get categories => 'Kategorien';

  @override
  String get addCategory => 'Kategorie hinzufügen';

  @override
  String get manageCategories => 'Kategorien verwalten';

  @override
  String get categoryGroup => 'Kategoriegruppe';

  @override
  String get editCategory => 'Kategorie bearbeiten';

  @override
  String get deleteCategory => 'Kategorie löschen';

  @override
  String get categoryName => 'Kategoriename';

  @override
  String get createCategory => 'Kategorie erstellen';

  @override
  String get editCategoryGroup => 'Gruppe bearbeiten';

  @override
  String get deleteCategoryGroup => 'Gruppe löschen';

  @override
  String get addCategoryGroup => 'Gruppe hinzufügen';

  @override
  String get groupName => 'Gruppenname';

  @override
  String get hideCategory => 'Kategorie ausblenden';

  @override
  String get hidden => 'Ausgeblendet';

  @override
  String get reorderGroups => 'Gruppen sortieren';

  @override
  String get reorderCategories => 'Kategorien sortieren';

  @override
  String get reorderHandle => 'Sortieren';

  @override
  String get color => 'Farbe';

  @override
  String get icon => 'Symbol';

  @override
  String get merge => 'Zusammenführen';

  @override
  String get search => 'Suchen';

  @override
  String get export => 'Exportieren';

  @override
  String get import => 'Importieren';

  @override
  String get importCsv => 'CSV importieren';

  @override
  String get selectFileToImport => 'Wählen Sie eine CSV-Datei für den Import';

  @override
  String get changeFile => 'Andere Datei';

  @override
  String get selectFile => 'Datei auswählen';

  @override
  String get dateFormat => 'Datumsformat';

  @override
  String get decimalSeparator => 'Dezimaltrennzeichen';

  @override
  String get dot => 'Punkt (.)';

  @override
  String get comma => 'Komma (,)';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get numberFormatSystem => 'Wie Sprache';

  @override
  String get negativeValuesAreOutflows => 'Negative Werte sind Ausgaben';

  @override
  String get columnMapping => 'Spaltenzuordnung';

  @override
  String get selectColumn => 'Spalte wählen';

  @override
  String get ignore => 'Ignorieren';

  @override
  String get continueToReview => 'Weiter zur Prüfung';

  @override
  String get budgeted => 'Budgetiert';

  @override
  String get activity => 'Aktivität';

  @override
  String get available => 'Verfügbar';

  @override
  String get budgetPreviousMonth => 'Wie im Vormonat budgetieren';

  @override
  String get budgetAverageSpent => 'Durchschnittsausgaben budgetieren';

  @override
  String get budgetZeroOut => 'Auf Null setzen';

  @override
  String get moveMoney => 'Geld verschieben';

  @override
  String get moveMoneyFrom => 'Verschieben von';

  @override
  String get moveMoneyTo => 'Verschieben nach';

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get noCategoriesTitle => 'Noch keine Kategorien';

  @override
  String get noCategoriesDescription =>
      'Legen Sie Kategorien an, um Ihr Geld zu budgetieren.';

  @override
  String get setupBudget => 'Budget einrichten';

  @override
  String get budgetTutorialTitle => 'Willkommen beim Budgetieren';

  @override
  String get budgetTutorialDescription =>
      'Tippen Sie auf einen Betrag, um zu budgetieren. Mit den Schnellaktionen weisen Sie Geld automatisch zu.';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get total => 'Gesamt';

  @override
  String get budgetedTooltip =>
      'Der Betrag, den Sie dieser Kategorie in diesem Monat zugewiesen haben.';

  @override
  String get activityTooltip =>
      'Die Summe der Transaktionen dieses Monats in dieser Kategorie.';

  @override
  String get availableTooltip =>
      'Was Sie noch ausgeben können: Budgetiert plus Aktivität plus Übertrag aus dem Vormonat.';

  @override
  String get categoryTooltip => 'Name der Kategorie.';

  @override
  String assignTo(String name) {
    return 'Zuweisen an $name';
  }

  @override
  String get viewMode => 'Ansichtsmodus';

  @override
  String get budgetUpdated => 'Budget aktualisiert';

  @override
  String get undo => 'Rückgängig';

  @override
  String get overspent => 'Überzogen';

  @override
  String get underfunded => 'Unterfinanziert';

  @override
  String get goalTarget => 'Zielbetrag';

  @override
  String get saveAsTemplate => 'Als Vorlage speichern';

  @override
  String get applyTemplate => 'Vorlage anwenden';

  @override
  String get templateName => 'Vorlagenname';

  @override
  String get templateSaved => 'Vorlage gespeichert';

  @override
  String get copyFromPreviousMonth => 'Vom Vormonat kopieren';

  @override
  String get resetBudget => 'Budget zurücksetzen';

  @override
  String resetBudgetConfirmation(String month) {
    return 'Sind Sie sicher, dass Sie das Budget für $month zurücksetzen möchten? Alle budgetierten Beträge werden auf Null gesetzt.';
  }

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get templates => 'Vorlagen';

  @override
  String get noTemplates => 'Keine Vorlagen';

  @override
  String get createTemplateDescription =>
      'Speichern Sie Ihre aktuellen Budgetzuweisungen als wiederverwendbare Vorlage.';

  @override
  String get deleteTemplate => 'Vorlage löschen';

  @override
  String get spendingByCategory => 'Ausgaben nach Kategorie';

  @override
  String get incomeVsExpense => 'Einnahmen vs. Ausgaben';

  @override
  String get netWorth => 'Nettovermögen';

  @override
  String get spendingTrends => 'Ausgabentrends';

  @override
  String get topPayees => 'Top-Empfänger';

  @override
  String get categoryBreakdown => 'Aufschlüsselung nach Kategorie';

  @override
  String get dateRange => 'Zeitraum';

  @override
  String get thisMonth => 'Dieser Monat';

  @override
  String get lastMonth => 'Letzter Monat';

  @override
  String get last3Months => 'Letzte 3 Monate';

  @override
  String get last6Months => 'Letzte 6 Monate';

  @override
  String get thisYear => 'Dieses Jahr';

  @override
  String get lastYear => 'Letztes Jahr';

  @override
  String get allTime => 'Gesamter Zeitraum';

  @override
  String get custom => 'Benutzerdefiniert';

  @override
  String get series => 'Datenreihe';

  @override
  String get exportReport => 'Bericht exportieren';

  @override
  String get selectReportToExport => 'Bericht wählen';

  @override
  String get exportFormat => 'Format';

  @override
  String get csv => 'CSV';

  @override
  String get pdf => 'PDF';

  @override
  String get image => 'Bild';

  @override
  String get share => 'Teilen';

  @override
  String get exporting => 'Wird exportiert …';

  @override
  String get budgetVsActual => 'Budget vs. Ist';

  @override
  String get filterCategories => 'Kategorien filtern';

  @override
  String get clear => 'Leeren';

  @override
  String get apply => 'Anwenden';

  @override
  String get noNotes => 'Keine Notizen für diesen Zeitraum.';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get editNote => 'Notiz bearbeiten';

  @override
  String get month => 'Monat';

  @override
  String get note => 'Notiz';

  @override
  String get enterNote => 'Bitte Notiz eingeben';

  @override
  String get deleteNoteConfirmationTitle => 'Notiz löschen?';

  @override
  String get deleteNoteConfirmationMessage =>
      'Dies kann nicht rückgängig gemacht werden.';

  @override
  String get noteDeleted => 'Notiz gelöscht';

  @override
  String get noteSaved => 'Notiz gespeichert';

  @override
  String get settings => 'Einstellungen';

  @override
  String get payees => 'Empfänger';

  @override
  String get payeeName => 'Name des Empfängers';

  @override
  String get mergePayee => 'Empfänger zusammenführen';

  @override
  String mergePayeeInto(String name) {
    return 'Zusammenführen mit $name';
  }

  @override
  String get deletePayeeConfirmation => 'Empfänger löschen?';

  @override
  String deletePayeeWarning(String name) {
    return 'Möchten Sie $name wirklich löschen? Die Transaktionen bleiben erhalten, aber ohne Empfänger.';
  }

  @override
  String mergeWarning(String target) {
    return 'Alle Transaktionen dieses Empfängers werden zu $target verschoben. Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get noPayees => 'Keine Empfänger';

  @override
  String get searchPayees => 'Empfänger suchen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get defaultAccount => 'Standardkonto';

  @override
  String get usageStats => 'Nutzungsstatistik';

  @override
  String get timesUsed => 'Anzahl Verwendungen';

  @override
  String get totalSpent => 'Ausgaben gesamt';

  @override
  String get lastUsed => 'Zuletzt verwendet';

  @override
  String get autoCategory => 'Automatische Kategorie';

  @override
  String get configuration => 'Einstellungen';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get none => 'Keine';

  @override
  String get defaultLabel => 'Standard';

  @override
  String get scheduledTransactions => 'Geplante Transaktionen';

  @override
  String get nextDate => 'Nächstes Datum';

  @override
  String get endDate => 'Enddatum';

  @override
  String get autoApprove => 'Automatisch bestätigen';

  @override
  String get createScheduledTransaction => 'Geplante Transaktion erstellen';

  @override
  String get editScheduledTransaction => 'Geplante Transaktion bearbeiten';

  @override
  String get schedule => 'Zeitplan';

  @override
  String get noScheduledTransactions => 'Keine geplanten Transaktionen';

  @override
  String get createScheduledTransactionDescription =>
      'Erstellen Sie geplante Transaktionen für wiederkehrende Rechnungen oder Einnahmen.';

  @override
  String get skip => 'Überspringen';

  @override
  String get upcoming => 'Anstehend';

  @override
  String get repeatEvery => 'Wiederholen alle';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String unitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wochen',
      one: 'Woche',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Monate',
      one: 'Monat',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jahre',
      one: 'Jahr',
    );
    return '$_temp0';
  }

  @override
  String get end => 'Ende';

  @override
  String get never => 'Nie';

  @override
  String get onDate => 'An einem Datum';

  @override
  String get afterOccurrences => 'Nach';

  @override
  String get occurrences => 'Wiederholungen';

  @override
  String get autoLock => 'Automatische Sperre';

  @override
  String get autoLockImmediate => 'Sofort';

  @override
  String autoLockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get autoLockNever => 'Nie';

  @override
  String get passwordsDoNotMatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get encrypted => 'Verschlüsselt';

  @override
  String get secure => 'Sicher';

  @override
  String get securitySettings => 'Sicherheit';

  @override
  String get securityAndData => 'Sicherheit & Daten';

  @override
  String get syncSettings => 'Synchronisierung';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String lastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get syncProvider => 'Speicherdienst';

  @override
  String get providerNone => 'Keiner';

  @override
  String get disconnect => 'Trennen';

  @override
  String get offlineMode => 'Offline-Modus';

  @override
  String get syncFrequency => 'Sync-Intervall';

  @override
  String get frequencyManual => 'Manuell';

  @override
  String get frequencyRealtime => 'Sofort';

  @override
  String get frequency15Min => 'Alle 15 Minuten';

  @override
  String get frequency1Hour => 'Stündlich';

  @override
  String get frequency4Hours => 'Alle 4 Stunden';

  @override
  String get quickAdd => 'Schnelleingabe';

  @override
  String get preview => 'Vorschau';

  @override
  String get confidence => 'Treffsicherheit';

  @override
  String get noAmount => 'Kein Betrag';

  @override
  String get payeeNotFound => 'Empfänger nicht gefunden';

  @override
  String get uncategorized => 'Nicht kategorisiert';

  @override
  String get editDetails => 'Details bearbeiten';

  @override
  String get create => 'Erstellen';

  @override
  String get parsingTips => 'Eingabetipps';

  @override
  String get parsingTipsDescription =>
      'Schreiben Sie einfach, was Sie ausgegeben haben, und die App erstellt daraus eine Transaktion.';

  @override
  String get saveImportProfile => 'Importprofil speichern';

  @override
  String get profileName => 'Profilname';

  @override
  String get profileSaved => 'Importprofil gespeichert';

  @override
  String get loadImportProfile => 'Profil laden';

  @override
  String get deleteProfileConfirmation =>
      'Möchten Sie dieses Profil wirklich löschen?';

  @override
  String get confirmImport => 'Import bestätigen';

  @override
  String get confirmImportDescription =>
      'Prüfen und bestätigen Sie die zu importierenden Transaktionen.';

  @override
  String importedTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen importiert',
      one: '1 Transaktion importiert',
    );
    return '$_temp0';
  }

  @override
  String get importSuccess => 'Import erfolgreich';

  @override
  String get duplicateWarning =>
      'Achtung: Diese Transaktion ist möglicherweise ein Duplikat.';

  @override
  String deduplicationComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Duplikatprüfung abgeschlossen. $count Duplikate gefunden.',
      one: 'Duplikatprüfung abgeschlossen. 1 Duplikat gefunden.',
      zero: 'Duplikatprüfung abgeschlossen. Keine Duplikate gefunden.',
    );
    return '$_temp0';
  }

  @override
  String get generalSettings => 'Allgemeine Einstellungen';

  @override
  String get currency => 'Währung';

  @override
  String get firstDayOfWeek => 'Erster Wochentag';

  @override
  String get theme => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get defaultCategory => 'Standardkategorie';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Hell';

  @override
  String get darkTheme => 'Dunkel';

  @override
  String get monday => 'Montag';

  @override
  String get saturday => 'Samstag';

  @override
  String get sunday => 'Sonntag';

  @override
  String get numberFormat => 'Zahlenformat';

  @override
  String get loadingAccounts => 'Konten werden geladen …';

  @override
  String get notificationSettings => 'Benachrichtigungen';

  @override
  String get scheduledTransactionNotifications => 'Geplante Transaktionen';

  @override
  String get budgetAlertNotifications => 'Budgetwarnungen';

  @override
  String get syncStatusNotifications => 'Synchronisierungsstatus';

  @override
  String get advancedSettings => 'Erweitert';

  @override
  String get clearCache => 'Cache leeren';

  @override
  String get cacheCleared => 'Cache geleert';

  @override
  String get factoryReset => 'Auf Werkseinstellungen zurücksetzen';

  @override
  String get factoryResetConfirmation =>
      'Möchten Sie die App wirklich auf Werkseinstellungen zurücksetzen? Dabei werden ALLE Daten gelöscht, auch Transaktionen, Budgets und Einstellungen. Dies kann nicht rückgängig gemacht werden. Automatische Sicherungen auf diesem Telefon bleiben erhalten.';

  @override
  String get factoryResetTitle => 'Auf Werkseinstellungen zurücksetzen?';

  @override
  String get factoryResetSuccess =>
      'Die App wurde zurückgesetzt. Bitte starten Sie sie neu.';

  @override
  String get helpAndSupport => 'Hilfe & Support';

  @override
  String get faq => 'FAQ';

  @override
  String get faqSubtitle => 'Häufig gestellte Fragen';

  @override
  String get userGuide => 'Benutzerhandbuch';

  @override
  String get userGuideSubtitle => 'So funktioniert LedgerZero';

  @override
  String get contactSupport => 'Support kontaktieren';

  @override
  String get contactSupportSubtitle => 'support@ledgerzero.app';

  @override
  String get errorOccurred => 'Ein Fehler ist aufgetreten';

  @override
  String get serverError => 'Die Verbindung zum Server ist fehlgeschlagen';

  @override
  String get cacheError =>
      'Zwischengespeicherte Daten konnten nicht geladen werden';

  @override
  String get databaseError => 'Der Datenbankzugriff ist fehlgeschlagen';

  @override
  String get syncError => 'Die Synchronisierung ist fehlgeschlagen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get ok => 'OK';

  @override
  String get dismiss => 'Schließen';

  @override
  String get incomeAndSalaries => 'Einkommen & Gehälter';

  @override
  String get accessibility => 'Barrierefreiheit';

  @override
  String get reducedMotion => 'Bewegung reduzieren';

  @override
  String get exportCsv => 'CSV exportieren';

  @override
  String get addSplit => 'Aufteilung hinzufügen';

  @override
  String get scheduledTransactionDefaultMemo => 'Geplante Transaktion';

  @override
  String deleteNamedTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String deleteCategoryTransactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Kategorie hat $count Transaktionen.',
      one: 'Diese Kategorie hat 1 Transaktion.',
      zero: 'Diese Kategorie hat keine Transaktionen.',
    );
    return '$_temp0';
  }

  @override
  String get deleteCategoryMoveOption =>
      'Alles in eine andere Kategorie verschieben';

  @override
  String get deleteCategoryMoveExplanation =>
      'Transaktionen, budgetierte Beträge, Regeln, geplante Transaktionen und Empfänger-Vorgaben werden in die gewählte Kategorie verschoben. „Zu budgetieren“ ändert sich nicht.';

  @override
  String get deleteCategoryNoTargetOption => 'Ohne Ersatz löschen';

  @override
  String get deleteCategoryNoTargetExplanation =>
      'Das in dieser Kategorie budgetierte Geld geht zurück an „Zu budgetieren“. Ihre Transaktionen verlieren die Kategorie und zählen ebenfalls zu „Zu budgetieren“. Regeln, geplante Transaktionen und Empfänger-Vorgaben, die sie verwenden, werden zurückgesetzt.';

  @override
  String get deleteCategoryTargetLabel => 'Zielkategorie';

  @override
  String get deleteCategoryNoOtherCategories =>
      'Es gibt keine andere Kategorie als Ziel.';

  @override
  String get deleteCategoryFailed =>
      'Die Kategorie konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get categoryDeletedMessage => 'Kategorie gelöscht';

  @override
  String get deleteGroupEmptyConfirmation =>
      'Diese Gruppe enthält keine Kategorien. Möchten Sie sie löschen?';

  @override
  String deleteGroupMoveExplanation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Gruppe enthält $count Kategorien.',
      one: 'Diese Gruppe enthält 1 Kategorie.',
    );
    return '$_temp0 Wählen Sie eine Gruppe, in die sie verschoben werden. Budgets und Transaktionen bleiben dabei erhalten.';
  }

  @override
  String get deleteGroupTargetLabel => 'Kategorien verschieben nach';

  @override
  String get deleteGroupNoOtherGroup =>
      'Diese Gruppe enthält Kategorien und es gibt keine andere Gruppe, in die sie verschoben werden können. Legen Sie zuerst eine weitere Gruppe an oder löschen Sie ihre Kategorien.';

  @override
  String get deleteGroupFailed =>
      'Die Gruppe konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get deleteAccountCloseRecommendation =>
      'Empfohlen: Schließen Sie das Konto stattdessen. Ein geschlossenes Konto wird ausgeblendet, behält aber alle Transaktionen und den Verlauf.';

  @override
  String get deleteAccountPermanentWarning =>
      'Beim Löschen werden alle Transaktionen und geplanten Transaktionen dieses Kontos endgültig entfernt. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountTransfersWarning =>
      'Umbuchungen von oder zu anderen Konten bleiben dort als normale, nicht kategorisierte Transaktionen erhalten. Dadurch ändert sich „Zu budgetieren“.';

  @override
  String get closeAccountInstead => 'Stattdessen schließen';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get accountClosedMessage => 'Konto geschlossen';

  @override
  String accountDeletedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Konto gelöscht. $count Umbuchungen in anderen Konten sind jetzt normale Transaktionen.',
      one:
          'Konto gelöscht. 1 Umbuchung in einem anderen Konto ist jetzt eine normale Transaktion.',
      zero: 'Konto gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountFailed =>
      'Das Konto konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get accountUpdateFailed =>
      'Das Konto konnte nicht aktualisiert werden. Bitte versuchen Sie es erneut.';

  @override
  String transferToAccount(String account) {
    return 'Umbuchung auf $account';
  }

  @override
  String transferFromAccount(String account) {
    return 'Umbuchung von $account';
  }

  @override
  String get deletePayeeFailed =>
      'Der Empfänger konnte nicht gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get mergePayeeFailed =>
      'Die Empfänger konnten nicht zusammengeführt werden. Bitte versuchen Sie es erneut.';

  @override
  String get reconcileAdjustmentMemo => 'Ausgleichsbuchung (Abgleich)';

  @override
  String get reconcileWorkingBalance => 'Aktueller Saldo';

  @override
  String get reconcileClearedBalance => 'Gebuchter Saldo';

  @override
  String get reconcileClearedUpToDate => 'Gebuchter Saldo bis zum Auszugsdatum';

  @override
  String get reconcileStatementDate => 'Auszugsdatum';

  @override
  String get reconcileStatementBalance => 'Saldo laut Kontoauszug';

  @override
  String get reconcileDifference => 'Differenz';

  @override
  String get reconcileExplanation =>
      'Alle gebuchten Transaktionen bis zum Auszugsdatum werden als abgeglichen markiert. Weicht der gebuchte Saldo vom Kontoauszug ab, wird eine nicht kategorisierte Ausgleichsbuchung erstellt; sie zählt zu „Zu budgetieren“.';

  @override
  String reconcileResultMatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Transaktionen abgeglichen. Der Saldo stimmt mit dem Kontoauszug überein.',
      one:
          '1 Transaktion abgeglichen. Der Saldo stimmt mit dem Kontoauszug überein.',
      zero:
          'Keine Transaktionen abzugleichen. Der Saldo stimmt mit dem Kontoauszug überein.',
    );
    return '$_temp0';
  }

  @override
  String reconcileResultAdjusted(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen abgeglichen.',
      one: '1 Transaktion abgeglichen.',
      zero: 'Keine Transaktionen abgeglichen.',
    );
    return '$_temp0 Eine Ausgleichsbuchung über $amount wurde erstellt.';
  }

  @override
  String get reconcileFailed =>
      'Das Konto konnte nicht abgeglichen werden. Bitte versuchen Sie es erneut.';

  @override
  String get fromAccount => 'Von Konto';

  @override
  String get txSplitSumMismatch =>
      'Die Teilbeträge müssen zusammen den Gesamtbetrag ergeben.';

  @override
  String get txSplitLineZero => 'Jede Teilbuchung braucht einen Betrag.';

  @override
  String get txTransferSameAccount =>
      'Quell- und Zielkonto müssen verschieden sein.';

  @override
  String get txTransferNoSplit =>
      'Eine Umbuchung kann nicht aufgeteilt werden.';

  @override
  String get txRecurringSplitUnsupported =>
      'Wiederkehrende aufgeteilte Transaktionen werden noch nicht unterstützt.';

  @override
  String get txRecurringTransferUnsupported =>
      'Wiederkehrende Umbuchungen werden noch nicht unterstützt.';

  @override
  String get txScheduledCreated => 'Geplante Transaktion erstellt';

  @override
  String get txSaveFailed => 'Die Transaktion konnte nicht gespeichert werden.';

  @override
  String get txReconciledChangeTitle => 'Abgeglichene Transaktion ändern?';

  @override
  String get txReconciledChangeMessage =>
      'Diese Transaktion wurde bereits mit einem Kontoauszug abgeglichen. Wenn Sie sie ändern, stimmt der abgeglichene Saldo nicht mehr mit dem Auszug überein.';

  @override
  String get txReconciledDeleteMessage =>
      'Darunter sind Transaktionen, die bereits mit einem Kontoauszug abgeglichen wurden. Wenn Sie sie löschen, stimmt der abgeglichene Saldo nicht mehr mit dem Auszug überein.';

  @override
  String get txChangeAnyway => 'Trotzdem ändern';

  @override
  String get txDeleteTitle => 'Transaktion löschen?';

  @override
  String txDeleteManyTitle(int count) {
    return '$count Transaktionen löschen?';
  }

  @override
  String get txDeleteMessage =>
      'Sie können das direkt nach dem Löschen rückgängig machen.';

  @override
  String get txDeleteTransferNote =>
      'Die Gegenbuchung der Umbuchung wird ebenfalls gelöscht.';

  @override
  String get txDeleteSplitNote =>
      'Die gesamte aufgeteilte Transaktion mit allen Teilbuchungen wird gelöscht.';

  @override
  String txDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen gelöscht',
      one: 'Transaktion gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get txActionFailed =>
      'Das hat nicht geklappt. Bitte versuchen Sie es erneut.';

  @override
  String get txSearchHint => 'Empfänger, Kategorie, Notiz oder Betrag suchen';

  @override
  String get txFilterPayees => 'Empfänger';

  @override
  String get txFilterAmountFrom => 'Betrag von';

  @override
  String get txFilterAmountTo => 'Betrag bis';

  @override
  String txCategoryActivityTitle(String category, String month) {
    return '$category: $month';
  }

  @override
  String get continueAction => 'Weiter';

  @override
  String get confirmAction => 'Bestätigen';

  @override
  String get confirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String passwordMinLength(int count) {
    return 'Verwenden Sie mindestens $count Zeichen';
  }

  @override
  String get passwordTooCommon =>
      'Dieses Passwort ist zu verbreitet. Bitte wählen Sie ein anderes.';

  @override
  String get passwordHint =>
      'Eine lange Passphrase aus mehreren Wörtern ist am leichtesten zu merken.';

  @override
  String passwordStrengthTitle(String label) {
    return 'Passwortstärke: $label';
  }

  @override
  String get passwordStrengthTooShort => 'zu kurz';

  @override
  String get passwordStrengthCommon => 'zu verbreitet';

  @override
  String get passwordStrengthWeak => 'schwach';

  @override
  String get passwordStrengthFair => 'mittel';

  @override
  String get passwordStrengthGood => 'gut';

  @override
  String get passwordStrengthStrong => 'stark';

  @override
  String get setupProtectTitle => 'Schützen Sie Ihre Daten';

  @override
  String get setupFailed =>
      'Die Einrichtung der Sicherheit ist fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get loginUnlock => 'Entsperren';

  @override
  String get lockNow => 'Jetzt sperren';

  @override
  String get privacySection => 'Datenschutz';

  @override
  String get crashReportsTitle => 'Absturzberichte speichern';

  @override
  String get crashReportsSubtitle =>
      'Standardmäßig aus. Wenn aktiviert, werden Fehler nur auf diesem Gerät protokolliert, ohne Beträge, E-Mail-Adressen und Datenbankwerte. Es wird nichts gesendet, außer Sie teilen das Protokoll selbst.';

  @override
  String get notificationAmountsTitle =>
      'Beträge in Benachrichtigungen anzeigen';

  @override
  String get notificationAmountsSubtitle =>
      'Wenn deaktiviert, sagen Erinnerungen nur, dass eine Transaktion fällig ist. So erscheinen keine Finanzdaten auf dem Sperrbildschirm.';

  @override
  String get diagnosticsTitle => 'Diagnoseprotokoll';

  @override
  String get diagnosticsSubtitle =>
      'Gespeicherte Absturzberichte ansehen und teilen';

  @override
  String get diagnosticsEmpty => 'Keine Diagnosedaten gespeichert.';

  @override
  String get diagnosticsShareExplanation =>
      'Genau dieser Inhalt wird geteilt. Bitte prüfen Sie ihn, bevor Sie ihn an jemanden senden.';

  @override
  String get diagnosticsShare => 'Diagnoseprotokoll teilen';

  @override
  String get diagnosticsDelete => 'Diagnosedaten löschen';

  @override
  String get diagnosticsDeleted => 'Diagnosedaten gelöscht';

  @override
  String get notificationScheduledTitle => 'Anstehende Transaktion';

  @override
  String get notificationScheduledBodyGeneric =>
      'Morgen ist eine geplante Transaktion fällig.';

  @override
  String notificationScheduledBodyAmount(String amount) {
    return 'Morgen ist eine geplante Transaktion über $amount fällig.';
  }

  @override
  String get backupCreateTitle => 'Sicherung erstellen';

  @override
  String get backupCreateExplanation =>
      'Eine vollständige Kopie Ihrer Daten, immer verschlüsselt mit einem Sicherungspasswort Ihrer Wahl. Bewahren Sie dieses Passwort auf: Ohne es lässt sich die Sicherung nicht öffnen. Für eine lesbare Kopie verwenden Sie stattdessen den JSON- oder CSV-Export.';

  @override
  String get backupPasswordLabel => 'Sicherungspasswort';

  @override
  String get backupCreating => 'Sicherung wird erstellt …';

  @override
  String get backupFailed =>
      'Die Sicherung ist fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get backupShareSubject => 'LedgerZero-Sicherung';

  @override
  String get restoreTitle => 'Sicherung wiederherstellen';

  @override
  String get restoreExplanation =>
      'Alle Daten auf diesem Gerät durch eine Sicherungsdatei (.lzbk) ersetzen.';

  @override
  String get restoreFromFile => 'Aus Datei wiederherstellen';

  @override
  String get restoreSelective =>
      'Transaktionen aus einer Sicherung übernehmen (Zeitraum)';

  @override
  String get restorePasswordTitle => 'Sicherungspasswort eingeben';

  @override
  String get restoreConfirmTitle => 'Alle Daten ersetzen?';

  @override
  String get restoreConfirmMessage =>
      'Alles auf diesem Gerät wird durch die Sicherung ersetzt. Wenn Sie die Synchronisierung nutzen, werden Änderungen, die nach dem Erstellen dieser Sicherung auf Ihren anderen Geräten gemacht wurden, wieder übernommen.';

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String get restoreSuccessTitle => 'Wiederherstellung abgeschlossen';

  @override
  String get restoreSuccessMessage =>
      'Ihre Daten wurden wiederhergestellt. Wenn Sie die Synchronisierung nutzen, wird dieses Gerät neu synchronisiert und neuere Änderungen von Ihren anderen Geräten werden wieder übernommen.';

  @override
  String get restoreWrongPassword =>
      'Falsches Sicherungspasswort oder die Datei ist beschädigt.';

  @override
  String get restoreInvalidFile =>
      'Diese Datei ist keine wiederherstellbare LedgerZero-Sicherung.';

  @override
  String get restoreNewerVersion =>
      'Diese Sicherung wurde mit einer neueren Version von LedgerZero erstellt. Bitte aktualisieren Sie zuerst die App.';

  @override
  String get restoreFailed =>
      'Die Wiederherstellung ist fehlgeschlagen. Ihre Daten wurden nicht verändert.';

  @override
  String selectiveRestoreSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen übernommen.',
      one: '1 Transaktion übernommen.',
      zero:
          'Nichts zu übernehmen: alle Transaktionen dieses Zeitraums sind schon da.',
    );
    return '$_temp0';
  }

  @override
  String syncPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen warten auf das Hochladen',
      one: '1 Änderung wartet auf das Hochladen',
      zero: 'Alle Änderungen hochgeladen',
    );
    return '$_temp0';
  }

  @override
  String get syncUpdateAppRequired =>
      'Ein anderes Gerät verwendet eine neuere Version von LedgerZero. Aktualisieren Sie die App, um dessen Änderungen zu synchronisieren.';

  @override
  String get syncLegacyFolderFound =>
      'Der Sync-Ordner enthält noch Dateien einer älteren LedgerZero-Version (Endung .json.gz). Sie werden nicht mehr verwendet und können gelöscht werden.';

  @override
  String syncQuarantineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungsdateien konnten nicht übernommen werden',
      one: '1 Änderungsdatei konnte nicht übernommen werden',
    );
    return '$_temp0';
  }

  @override
  String get syncQuarantineExplanation =>
      'Änderungen des betroffenen Geräts warten, bis die Datei übernommen werden kann. Andere Geräte synchronisieren weiter.';

  @override
  String get syncQuarantineRetry => 'Erneut versuchen';

  @override
  String get syncQuarantineShare => 'Diagnose teilen';

  @override
  String get syncQuarantineSkip => 'Datei überspringen';

  @override
  String get syncQuarantineSkipConfirm =>
      'Die Änderungen in dieser Datei werden jetzt nicht übernommen. Das Gerät, das sie geschrieben hat, wird um einen Schnappschuss gebeten, der sie später nachliefert. Datei überspringen?';

  @override
  String get syncConflictsTitle => 'Sync-Konflikte';

  @override
  String syncConflictsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen wurden durch neuere ersetzt',
      one: '1 Änderung wurde durch eine neuere ersetzt',
      zero: 'Keine Konflikte',
    );
    return '$_temp0';
  }

  @override
  String get syncConflictsExplanation =>
      'Diese Änderungen auf diesem Gerät wurden durch neuere Änderungen auf einem anderen Gerät ersetzt. Behalten Sie Ihre Version, um sie auf allen Geräten erneut anzuwenden.';

  @override
  String get syncConflictsEmpty => 'Keine Sync-Konflikte.';

  @override
  String get syncConflictKeepMine => 'Meine behalten';

  @override
  String get syncConflictDismiss => 'Verwerfen';

  @override
  String get syncConflictKeepFailed =>
      'Ihre Version konnte nicht wiederhergestellt werden, weil sie auf gelöschte Daten verweist.';

  @override
  String get syncConflictMine => 'Dieses Gerät';

  @override
  String get syncConflictTheirs => 'Anderes Gerät';

  @override
  String get syncConflictDeleted => 'Gelöscht';

  @override
  String syncConflictResolvedAt(String time) {
    return 'Ersetzt am $time';
  }

  @override
  String get syncTableAccounts => 'Konto';

  @override
  String get syncTableCategories => 'Kategorie';

  @override
  String get syncTableCategoryGroups => 'Kategoriegruppe';

  @override
  String get syncTableTransactions => 'Transaktion';

  @override
  String get syncTablePayees => 'Empfänger';

  @override
  String get syncTableBudgets => 'Budget';

  @override
  String get syncTableScheduledTransactions => 'Geplante Transaktion';

  @override
  String get syncTableBudgetTemplates => 'Budgetvorlage';

  @override
  String get syncTableReportNotes => 'Berichtsnotiz';

  @override
  String get syncTableImportProfiles => 'Importprofil';

  @override
  String get syncTableRules => 'Regel';

  @override
  String get syncStatusConnected => 'Verbunden';

  @override
  String get syncStatusDisconnected => 'Nicht verbunden';

  @override
  String get syncStatusSyncing => 'Wird synchronisiert …';

  @override
  String get syncStatusPaused => 'Pausiert, solange die App gesperrt ist';

  @override
  String get pickerNoMatches => 'Keine Treffer';

  @override
  String get scheduledDeleteConfirmation =>
      'Diese geplante Transaktion löschen? Bereits erstellte Transaktionen bleiben erhalten.';

  @override
  String get scheduledSaveFailed =>
      'Die geplante Transaktion konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String get scheduledLoadFailed =>
      'Die geplante Transaktion konnte nicht geladen werden.';

  @override
  String get scheduledActionFailed =>
      'Die geplante Transaktion konnte nicht aktualisiert werden. Bitte versuchen Sie es erneut.';

  @override
  String get incomeEmpty => 'Kein wiederkehrendes Einkommen eingerichtet';

  @override
  String get incomeAddTitle => 'Gehalt / Einkommen hinzufügen';

  @override
  String get incomeAddButton => 'Einkommen hinzufügen';

  @override
  String get incomeEditTitle => 'Einkommen bearbeiten';

  @override
  String get incomeUnknownSource => 'Unbekannte Quelle';

  @override
  String get incomeSourceName => 'Name der Quelle (z. B. Mein Gehalt)';

  @override
  String get incomeNameRequired => 'Bitte geben Sie einen Namen ein';

  @override
  String get incomeDepositAccount => 'Einzahlungskonto';

  @override
  String get incomeSaveButton => 'Einkommen speichern';

  @override
  String get incomeSaveFailed =>
      'Das Einkommen konnte nicht gespeichert werden. Bitte versuchen Sie es erneut.';

  @override
  String recurrenceEvery(int count, String unit) {
    return 'Alle $count $unit';
  }

  @override
  String get ynabImportTitle => 'YNAB-Migration';

  @override
  String get ynabImportSelectVersion => 'Wählen Sie Ihre YNAB-Version';

  @override
  String get ynabImportMethodCsv => 'nYNAB (CSV-Export)';

  @override
  String get ynabImportMethodYnab4 => 'YNAB 4 (Classic)';

  @override
  String get ynabImportMethodHint =>
      'Für nYNAB: Exportieren Sie Ihr Budget in der Web-App als CSV.\nFür YNAB 4: Wählen Sie Ihren Budget-Ordner (Endung .ynab4).';

  @override
  String get ynabImportUploadCsvTitle => 'CSV-Dateien auswählen';

  @override
  String get ynabImportNotSelected => 'Nicht ausgewählt';

  @override
  String get ynabImportNextPreview => 'Weiter: Vorschau';

  @override
  String get ynabImportSelectFolderTitle => 'YNAB4-Ordner auswählen';

  @override
  String get ynabImportBudgetFolder => 'Budget-Ordner';

  @override
  String get ynabImportPreviewTitle => 'Importvorschau';

  @override
  String get ynabImportPreviewSubtitle =>
      'Prüfen Sie die in Ihren Importdateien gefundenen Daten.';

  @override
  String get ynabImportAccountClosed => 'Geschlossen';

  @override
  String get ynabImportAccountActive => 'Aktiv';

  @override
  String get ynabImportAccountTypeChecking => 'Girokonto';

  @override
  String get ynabImportAccountTypeSavings => 'Sparkonto';

  @override
  String get ynabImportAccountTypeCredit => 'Kreditkarte';

  @override
  String get ynabImportAccountTypeCash => 'Bargeld';

  @override
  String ynabImportAccountSubtitle(String type, String status) {
    return '$type • $status';
  }

  @override
  String ynabImportCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '1 Kategorie',
    );
    return '$_temp0';
  }

  @override
  String get ynabImportTotalTransactions => 'Transaktionen gesamt';

  @override
  String get ynabImportBudgetEntries => 'Budgeteinträge';

  @override
  String get ynabImportScheduledTransactions => 'Geplante Transaktionen';

  @override
  String get ynabImportConfirm => 'Bestätigen und importieren';

  @override
  String get ynabImportInProgressTitle => 'Ihr Budget wird übernommen …';

  @override
  String get ynabImportInProgressBody =>
      'Dies kann je nach Umfang Ihres Verlaufs einen Moment dauern.';

  @override
  String get ynabImportDoNotClose =>
      'Bitte schließen Sie die App nicht und wechseln Sie nicht den Bildschirm.';

  @override
  String get ynabImportSuccessTitle => 'Willkommen bei LedgerZero!';

  @override
  String get ynabImportSuccessBody =>
      'Ihre YNAB-Daten wurden erfolgreich übernommen.';

  @override
  String get ynabImportStartBudgeting => 'Mit dem Budgetieren beginnen';

  @override
  String get ynabImportErrorFilePick =>
      'Die Datei konnte nicht geöffnet werden. Bitte versuchen Sie es erneut.';

  @override
  String get ynabImportErrorFolderPick =>
      'Der Ordner konnte nicht geöffnet werden. Bitte versuchen Sie es erneut.';

  @override
  String get ynabImportErrorFilesMissing =>
      'Bitte wählen Sie sowohl Register.csv als auch Budget.csv aus.';

  @override
  String get ynabImportErrorFolderMissing =>
      'Bitte wählen Sie den YNAB-4-Budget-Ordner aus.';

  @override
  String ynabImportErrorMissingColumns(String columns) {
    return 'In Register.csv fehlen erforderliche Spalten: $columns. Bitte exportieren Sie das Register erneut aus YNAB.';
  }

  @override
  String get ynabImportErrorInvalidYnab4 =>
      'Dieser Ordner ist kein gültiges YNAB-4-Budget. Bitte wählen Sie den Ordner mit der Endung .ynab4.';

  @override
  String get ynabImportErrorUnreadable =>
      'Die ausgewählten Dateien konnten nicht gelesen werden. Bitte prüfen Sie, ob es sich um unveränderte YNAB-Exporte handelt.';

  @override
  String get ynabImportErrorImportFailed =>
      'Der Import ist fehlgeschlagen. Es wurden keine Daten geändert; bitte versuchen Sie es erneut.';

  @override
  String get exportFailedGeneric =>
      'Der Export ist fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get emptyAccountTransactionsMessage =>
      'Transaktionen, die Sie diesem Konto hinzufügen, erscheinen hier.';

  @override
  String get noMatchingTransactions => 'Keine passenden Transaktionen';

  @override
  String get noMatchingTransactionsMessage =>
      'Versuchen Sie eine andere Suche oder setzen Sie die Filter zurück.';

  @override
  String get emptyTransactionsMessage =>
      'Erfassen Sie Ihre erste Transaktion, um sie hier zu sehen.';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get rules => 'Regeln';

  @override
  String get rulesSettingsSubtitle =>
      'Neue und importierte Transaktionen automatisch kategorisieren';

  @override
  String get settingsManageSection => 'Daten verwalten';

  @override
  String get importFailedGeneric =>
      'Der Import ist fehlgeschlagen. Bitte prüfen Sie die Datei und versuchen Sie es erneut.';

  @override
  String get clearCacheFailed => 'Der Cache konnte nicht geleert werden.';

  @override
  String get backupAndExport => 'Sicherung & Export';

  @override
  String get exportPlaintextWarning =>
      'Exporte sind nicht verschlüsselt: Jeder, der die Datei erhält, kann sie lesen.';

  @override
  String get exportAllCsv => 'Alle Transaktionen (CSV)';

  @override
  String get exportAllCsvSubtitle => 'Eine Tabelle mit allen Transaktionen';

  @override
  String get exportFilteredCsv => 'Gefilterte Transaktionen (CSV)';

  @override
  String get exportFilteredCsvSubtitle =>
      'Zeitraum, Konten und Kategorien auswählen';

  @override
  String get exportAllJson => 'Alle Daten (JSON)';

  @override
  String get exportAllJsonSubtitle =>
      'Alle Daten in einem Format, das andere Apps lesen können';

  @override
  String get backupReminderFrequency => 'Sicherungserinnerung';

  @override
  String get startDate => 'Startdatum';

  @override
  String get exportFilterAll => 'Noch keine vorhanden';

  @override
  String get exportFilterHint =>
      'Ist nichts ausgewählt, wird alles exportiert.';

  @override
  String importSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen',
      one: '1 Transaktion',
    );
    return '$_temp0';
  }

  @override
  String categoriesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Kategorien importiert',
      one: '1 neue Kategorie importiert',
      zero: 'Keine neuen Kategorien',
    );
    return '$_temp0';
  }

  @override
  String get categoryImportInvalidFile =>
      'Diese Datei ist keine Kategorienliste. Erwartet werden die Spalten Group, Category (und optional Hidden).';

  @override
  String get help => 'Hilfe';

  @override
  String get noMatchingCategories => 'Keine passenden Kategorien';

  @override
  String get noCategoriesYet =>
      'Noch keine Kategorien. Legen Sie zuerst eine Kategoriegruppe an.';

  @override
  String get notificationChannelScheduledName => 'Geplante Transaktionen';

  @override
  String get notificationChannelScheduledDescription =>
      'Erinnerungen an anstehende geplante Transaktionen';

  @override
  String get notificationChannelBackupName => 'Sicherungserinnerungen';

  @override
  String get notificationChannelBackupDescription =>
      'Erinnerungen, Ihre Daten zu sichern';

  @override
  String get notificationChannelSyncName => 'Synchronisierungsstatus';

  @override
  String get notificationChannelSyncDescription =>
      'Benachrichtigungen, wenn eine Synchronisierung fehlschlägt';

  @override
  String get notificationChannelBudgetName => 'Budgetwarnungen';

  @override
  String get notificationChannelBudgetDescription =>
      'Warnungen, wenn eine Kategorie überzogen ist';

  @override
  String get notificationOpenAction => 'Öffnen';

  @override
  String get notificationBackupTitle => 'Sicherungserinnerung';

  @override
  String get notificationBackupBody =>
      'Seit einer Weile hat keine Sicherung dieses Telefon verlassen. Tippen Sie hier, um eine an einem anderen Ort zu speichern; die Android-Sicherung deckt, wenn sie eingeschaltet ist, auch ein verlorenes Telefon ab.';

  @override
  String get notificationSyncFailedTitle => 'Synchronisierung fehlgeschlagen';

  @override
  String get notificationSyncFailedBody =>
      'Ihre Daten konnten nicht synchronisiert werden. Tippen Sie hier, um die Synchronisierungseinstellungen zu öffnen.';

  @override
  String get notificationBudgetAlertTitle => 'Kategorie überzogen';

  @override
  String get notificationBudgetAlertBodyGeneric =>
      'Eine Budgetkategorie ist in diesem Monat überzogen. Tippen Sie hier, um Ihr Budget zu prüfen.';

  @override
  String notificationBudgetAlertBodyAmount(String category, String amount) {
    return '$category ist in diesem Monat um $amount überzogen.';
  }

  @override
  String get firstAccountTitle => 'Beginnen Sie mit einem Konto';

  @override
  String get firstAccountExplanation =>
      'Geben Sie den aktuellen Kontostand eines Kontos ein, das Sie täglich nutzen. Dieser Betrag wird zu „Zu budgetieren“ und kann Ihren Kategorien zugewiesen werden. Weitere Konten können Sie später hinzufügen.';

  @override
  String get budgetNoAccountsMessage =>
      'Legen Sie zuerst ein Konto an: Sein Kontostand ist das Geld, das Sie Ihren Kategorien zuweisen.';

  @override
  String get noAccountsYet => 'Noch keine Konten';

  @override
  String get noMatchingAccounts => 'Keine passenden Konten';

  @override
  String get csvParseFailedGeneric =>
      'Diese Datei konnte nicht als CSV gelesen werden. Bitte prüfen Sie das Format.';

  @override
  String get filePickFailedGeneric => 'Die Datei konnte nicht geöffnet werden.';

  @override
  String get reportNoDataToExport =>
      'Für diesen Bericht gibt es keine Daten zum Exportieren.';

  @override
  String amountSemanticsAvailable(String amount) {
    return '$amount verfügbar';
  }

  @override
  String amountSemanticsOverspent(String amount) {
    return '$amount überzogen';
  }

  @override
  String amountSemanticsBudgeted(String amount) {
    return '$amount budgetiert';
  }

  @override
  String amountSemanticsActivity(String amount) {
    return 'Aktivität $amount';
  }

  @override
  String amountSemanticsBalance(String amount) {
    return 'Saldo $amount';
  }

  @override
  String amountSemanticsToBeBudgeted(String amount) {
    return '$amount zu budgetieren';
  }

  @override
  String amountSemanticsOverbudgeted(String amount) {
    return '$amount zu viel budgetiert';
  }

  @override
  String amountSemanticsInflow(String amount) {
    return 'Einnahme $amount';
  }

  @override
  String amountSemanticsOutflow(String amount) {
    return 'Ausgabe $amount';
  }

  @override
  String amountSemanticsSpentOfBudgeted(String spent, String budgeted) {
    return '$spent von $budgeted ausgegeben';
  }

  @override
  String chartBarSemantics(String items) {
    return 'Balkendiagramm: $items';
  }

  @override
  String chartPieSemantics(String items) {
    return 'Kreisdiagramm: $items';
  }

  @override
  String chartLineSemantics(String series) {
    return 'Liniendiagramm. $series';
  }

  @override
  String chartLineSeriesSemantics(
    String series,
    String start,
    String end,
    String min,
    String max,
    String latest,
  ) {
    return '$series vom $start bis $end: niedrigster Wert $min, höchster Wert $max, zuletzt $latest';
  }

  @override
  String chartBudgetVsActualSemantics(String items) {
    return 'Budget vs. Ist: $items';
  }

  @override
  String chartBudgetVsActualItemSemantics(
    String category,
    String budgeted,
    String actual,
  ) {
    return '$category: $budgeted budgetiert, $actual ausgegeben';
  }

  @override
  String get chartOthers => 'Sonstige';

  @override
  String get chartTotalZero => 'Die Gesamtausgaben betragen null';

  @override
  String get tutorialNext => 'Weiter';

  @override
  String get tutorialFinish => 'Fertig';

  @override
  String get transactionNoPayee => 'Kein Empfänger';

  @override
  String get transactionNotApproved => 'Noch nicht bestätigt';

  @override
  String get transactionStatusReconciled => 'Abgeglichen';

  @override
  String transactionClearStatusTooltip(String status) {
    return '$status. Zum Ändern tippen';
  }

  @override
  String get accountTypeChecking => 'Girokonto';

  @override
  String get accountTypeSavings => 'Sparkonto';

  @override
  String get accountTypeCredit => 'Kreditkarte';

  @override
  String get accountTypeCash => 'Bargeld';

  @override
  String get budgetGoalUnderfunded => 'Unter dem Zielbetrag';

  @override
  String get close => 'Schließen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get fieldRequired => 'Pflichtfeld';

  @override
  String get tapToSelect => 'Zum Auswählen tippen';

  @override
  String get pickerSelectCategory => 'Kategorie wählen';

  @override
  String get pickerSelectPayee => 'Empfänger wählen';

  @override
  String get pickerSelectAccount => 'Konto wählen';

  @override
  String get ruleChooseTemplate => 'Vorlage wählen';

  @override
  String get ruleNeedsCondition => 'Fügen Sie mindestens eine Bedingung hinzu.';

  @override
  String get ruleNeedsAction => 'Fügen Sie mindestens eine Aktion hinzu.';

  @override
  String get ruleDeleteTitle => 'Regel löschen?';

  @override
  String get ruleDeleteMessage => 'Möchten Sie diese Regel wirklich löschen?';

  @override
  String get ruleEditTitle => 'Regel bearbeiten';

  @override
  String get ruleNewTitle => 'Neue Regel';

  @override
  String get ruleUseTemplate => 'Vorlage verwenden';

  @override
  String get ruleNameLabel => 'Name der Regel';

  @override
  String get ruleActive => 'Aktiv';

  @override
  String get ruleConditionsHeading => 'Bedingungen';

  @override
  String get ruleActionsHeading => 'Aktionen';

  @override
  String get ruleMatchLabel => 'Gilt, wenn';

  @override
  String get ruleMatchAll => 'alle Bedingungen zutreffen';

  @override
  String get ruleMatchAny => 'mindestens eine Bedingung zutrifft';

  @override
  String get ruleAddCondition => 'Bedingung hinzufügen';

  @override
  String get ruleAddAction => 'Aktion hinzufügen';

  @override
  String get ruleSave => 'Regel speichern';

  @override
  String get ruleFieldLabel => 'Feld';

  @override
  String get ruleOperatorLabel => 'Vergleich';

  @override
  String get ruleValueLabel => 'Wert';

  @override
  String get ruleActionLabel => 'Aktion';

  @override
  String get ruleFieldPayee => 'Empfänger';

  @override
  String get ruleFieldAmount => 'Betrag';

  @override
  String get ruleFieldDescription => 'Notiz / Verwendungszweck';

  @override
  String get ruleOperatorEquals => 'ist gleich';

  @override
  String get ruleOperatorContains => 'enthält';

  @override
  String get ruleOperatorStartsWith => 'beginnt mit';

  @override
  String get ruleOperatorEndsWith => 'endet mit';

  @override
  String get ruleOperatorGreaterThan => 'ist größer als';

  @override
  String get ruleOperatorLessThan => 'ist kleiner als';

  @override
  String get ruleOperatorRegex => 'entspricht Muster (Regex)';

  @override
  String get ruleActionSetCategory => 'Kategorie setzen';

  @override
  String get ruleActionSetPayee => 'Empfänger setzen';

  @override
  String get ruleActionSetAccount => 'Konto setzen';

  @override
  String get ruleActionSetMemo => 'Notiz setzen';

  @override
  String get ruleActionMarkCleared => 'Als gebucht markieren';

  @override
  String get ruleActionMarkApproved => 'Als bestätigt markieren';

  @override
  String ruleActionSummarySetCategory(String name) {
    return 'Kategorie auf „$name“ setzen';
  }

  @override
  String ruleActionSummarySetPayee(String name) {
    return 'Empfänger auf „$name“ setzen';
  }

  @override
  String ruleActionSummarySetAccount(String name) {
    return 'Konto auf „$name“ setzen';
  }

  @override
  String ruleActionSummarySetMemo(String memo) {
    return 'Notiz auf „$memo“ setzen';
  }

  @override
  String ruleActionSummaryFlag(String action, String value) {
    return '$action: $value';
  }

  @override
  String get ruleTemplatePayeeTitle => 'Nach Empfängername kategorisieren';

  @override
  String get ruleTemplatePayeeDescription =>
      'Setzt eine Kategorie, wenn der Empfängername ein Stichwort enthält.';

  @override
  String get ruleTemplateAutoClearTitle => 'Kleinbeträge als gebucht markieren';

  @override
  String get ruleTemplateAutoClearDescription =>
      'Markiert Transaktionen unter einem bestimmten Betrag als gebucht.';

  @override
  String get ruleTemplateAutoApproveTitle =>
      'Wiederkehrende Rechnung bestätigen';

  @override
  String get ruleTemplateAutoApproveDescription =>
      'Bestätigt Transaktionen eines Empfängers automatisch (z. B. Netflix).';

  @override
  String get ruleTemplateKeywordTitle => 'Nach Stichwort kategorisieren';

  @override
  String get ruleTemplateKeywordDescription =>
      'Setzt eine Kategorie anhand eines Stichworts in Notiz oder Verwendungszweck.';

  @override
  String get ruleTemplateKeywordExample => 'Kaffee';

  @override
  String rulesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Regeln importiert',
      one: '1 Regel importiert',
      zero: 'Keine Regeln importiert',
    );
    return '$_temp0';
  }

  @override
  String get rulesNoneToApply => 'Es gibt keine Regeln zum Anwenden.';

  @override
  String get rulesApplyTitle => 'Regeln anwenden?';

  @override
  String get rulesApplyMessage =>
      'Alle vorhandenen Transaktionen werden geprüft und die aktiven Regeln angewendet. Dies lässt sich nicht automatisch rückgängig machen.';

  @override
  String rulesApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen aktualisiert',
      one: '1 Transaktion aktualisiert',
      zero: 'Keine Transaktionen geändert',
    );
    return '$_temp0';
  }

  @override
  String get rulesMenuImport => 'Regeln importieren';

  @override
  String get rulesMenuExport => 'Regeln exportieren';

  @override
  String get rulesMenuApplyAll => 'Auf alle Transaktionen anwenden';

  @override
  String get rulesMenuSuggest => 'Regeln aus dem Verlauf vorschlagen';

  @override
  String rulesConflictsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Regelkonflikte gefunden',
      one: '1 Regelkonflikt gefunden',
    );
    return '$_temp0';
  }

  @override
  String get rulesConflictsTitle => 'Regelkonflikte';

  @override
  String rulesConflictPair(String first, String second) {
    return '$first vs. $second';
  }

  @override
  String get rulesConflictExplanation =>
      'Gleiche Bedingungen, aber widersprüchliche Aktionen.';

  @override
  String get view => 'Anzeigen';

  @override
  String get rulesEmpty => 'Noch keine Regeln';

  @override
  String get rulesCreate => 'Regel erstellen';

  @override
  String get rulesReorderFailed =>
      'Die neue Reihenfolge konnte nicht gespeichert werden.';

  @override
  String ruleConditionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bedingungen',
      one: '1 Bedingung',
    );
    return '$_temp0';
  }

  @override
  String ruleActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen',
      one: '1 Aktion',
    );
    return '$_temp0';
  }

  @override
  String ruleSummary(String conditions, String actions) {
    return '$conditions, $actions';
  }

  @override
  String get rulesNoSuggestions =>
      'In Ihrem Verlauf wurden keine Vorschläge gefunden.';

  @override
  String get rulesSuggestedTitle => 'Vorgeschlagene Regeln';

  @override
  String get ruleAdded => 'Regel hinzugefügt';

  @override
  String ruleSuggestionName(String payee) {
    return '$payee automatisch kategorisieren';
  }

  @override
  String ruleSuggestionDescription(String payee) {
    return 'Transaktionen von $payee haben fast immer dieselbe Kategorie.';
  }

  @override
  String get accountSearchHint => 'Konten durchsuchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get filter => 'Filtern';

  @override
  String get sort => 'Sortieren';

  @override
  String get accountShowClosed => 'Geschlossene Konten anzeigen';

  @override
  String get accountSortNameAsc => 'Name (A–Z)';

  @override
  String get accountSortNameDesc => 'Name (Z–A)';

  @override
  String get accountSortBalanceAsc => 'Saldo (niedrigster zuerst)';

  @override
  String get accountSortBalanceDesc => 'Saldo (höchster zuerst)';

  @override
  String get accountSortType => 'Kontotyp';

  @override
  String get draftRestored => 'Entwurf wiederhergestellt';

  @override
  String get accountUpdated => 'Konto aktualisiert';

  @override
  String get accountCreated => 'Konto angelegt';

  @override
  String get unsavedChangesTitle => 'Änderungen verwerfen?';

  @override
  String get unsavedChangesMessage =>
      'Sie haben ungespeicherte Änderungen. Möchten Sie sie verwerfen?';

  @override
  String get discard => 'Verwerfen';

  @override
  String get editAccount => 'Konto bearbeiten';

  @override
  String get addAccount => 'Konto hinzufügen';

  @override
  String get accountNameLabel => 'Kontoname';

  @override
  String get accountNameHint => 'z. B. Girokonto Sparkasse';

  @override
  String get accountNameHelper => 'Ein Name, an dem Sie das Konto erkennen';

  @override
  String get accountNameRequired => 'Bitte geben Sie einen Kontonamen ein';

  @override
  String get accountTypeLabel => 'Kontotyp';

  @override
  String get accountTypeHelper => 'Wählen Sie die Art des Kontos';

  @override
  String get startingBalanceLabel => 'Anfangssaldo';

  @override
  String get startingBalanceHelper => 'Der aktuelle Kontostand';

  @override
  String get invalidNumber => 'Ungültige Zahl';

  @override
  String colorOption(int index) {
    return 'Farbe $index';
  }

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get accountIconWallet => 'Geldbörse';

  @override
  String get accountIconBank => 'Bank';

  @override
  String get accountIconCard => 'Karte';

  @override
  String get accountIconCash => 'Bargeld';

  @override
  String get accountIconSavings => 'Sparschwein';

  @override
  String get accountIconInvestment => 'Geldanlage';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get closeSelection => 'Auswahl beenden';

  @override
  String get back => 'Zurück';

  @override
  String get deleteSelected => 'Auswahl löschen';

  @override
  String get approveSelected => 'Auswahl bestätigen';

  @override
  String get categorizeSelected => 'Auswahl kategorisieren';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get filters => 'Filter';

  @override
  String get status => 'Status';

  @override
  String get noAccountsFound => 'Keine Konten gefunden';

  @override
  String get noCategoriesFound => 'Keine Kategorien gefunden';

  @override
  String get selectDateRange => 'Zeitraum wählen';

  @override
  String dateRangeValue(String start, String end) {
    return '$start – $end';
  }

  @override
  String get quickAddHint => 'z. B. „Pizza bei Mario 15 €“';

  @override
  String quickAddConfidence(int percent) {
    return '$percent % Treffer';
  }

  @override
  String get quickAddExamplesHeading => 'Beispiele:';

  @override
  String get quickAddDetectsHeading => 'Die App erkennt:';

  @override
  String get quickAddExample1 => '„Mittagessen 15“';

  @override
  String get quickAddExample2 => '„Kaffee 3,50 € bei Starbucks“';

  @override
  String get quickAddExample3 => '„Tanken 60 gestern“';

  @override
  String get quickAddExample4 => '„Gehalt 3000“ (Einnahme)';

  @override
  String bulletItem(String text) {
    return '• $text';
  }

  @override
  String get quickAddTipsTooltip => 'Tipps';

  @override
  String get tutTxAmountTitle => 'Betrag eingeben';

  @override
  String get tutTxAmountBody => 'Geben Sie zuerst den Betrag ein.';

  @override
  String get tutTxPayeeTitle => 'Empfänger wählen';

  @override
  String get tutTxPayeeBody =>
      'Wählen Sie, an wen Sie gezahlt haben oder wer Sie bezahlt hat. Neue Empfänger werden automatisch gespeichert.';

  @override
  String get tutTxCategoryTitle => 'Kategorie zuweisen';

  @override
  String get tutTxCategoryBody =>
      'Mit der Kategorie wird Ihr Budget aktualisiert.';

  @override
  String get tutTxSaveTitle => 'Speichern';

  @override
  String get tutTxSaveBody =>
      'Tippen Sie hier zum Speichern. Mit „Speichern & Weiter“ bleibt das Formular für die nächste Transaktion offen.';

  @override
  String get tutBudgetWelcomeTitle => 'Willkommen in Ihrem Budget';

  @override
  String get tutBudgetWelcomeBody => 'Hier planen Sie Ihre Ausgaben.';

  @override
  String get tutBudgetMonthTitle => 'Monat wählen';

  @override
  String get tutBudgetMonthBody =>
      'Wechseln Sie den Monat, um vorauszuplanen oder frühere Budgets anzusehen.';

  @override
  String get tutBudgetTbbTitle => 'Zu budgetieren';

  @override
  String get tutBudgetTbbBody =>
      'Geld, das Sie noch nicht zugewiesen haben. Verteilen Sie es auf Kategorien, bis hier null steht.';

  @override
  String get tutBudgetCategoriesTitle => 'Kategorien';

  @override
  String get tutBudgetCategoriesBody =>
      'Tippen Sie auf eine Kategorie, um Geld zuzuweisen. Sie können Geld auch zwischen Kategorien verschieben.';

  @override
  String get tutSyncProviderTitle => 'Speicherdienst wählen';

  @override
  String get tutSyncProviderBody =>
      'Synchronisieren Sie mit einem zweiten Telefon über Ihr WLAN: Koppeln Sie die Telefone, indem Sie einen QR-Code scannen. Alles wird verschlüsselt, bevor es dieses Telefon verlässt.';

  @override
  String get accessibilityVisualSection => 'Darstellung';

  @override
  String get highContrastTitle => 'Hoher Kontrast';

  @override
  String get highContrastSubtitle => 'Stärkerer Kontrast für Farben und Rahmen';

  @override
  String get faqBudgetingQ => 'Wie funktioniert das Umschlagprinzip?';

  @override
  String get faqBudgetingA =>
      'Sie geben jedem Euro eine Aufgabe: Verteilen Sie Ihr Geld auf Kategorien, bis „Zu budgetieren“ bei null steht. Ausgegeben wird, was in einer Kategorie verfügbar ist. Wenn Sie zu viel ausgeben, gleichen Sie das mit Geld aus einer anderen Kategorie aus.';

  @override
  String get faqSafeQ => 'Sind meine Daten sicher?';

  @override
  String get faqSafeA =>
      'Ihr Budget liegt auf Ihrem Telefon, im privaten App-Speicher von LedgerZero, den Android vor anderen Apps abschirmt und mit Ihrer Displaysperre schützt. Die App-Sperre schützt zusätzlich mit Fingerabdruck, Gesicht oder Geräte-PIN. Sicherungsdateien und synchronisierte Daten werden mit Ihrem Passwort bzw. Ihrer Passphrase verschlüsselt, bevor sie das Telefon verlassen. Ist die Android-Sicherung eingeschaltet, bewahrt Android in Ihrem Google-Konto eine Ende-zu-Ende-verschlüsselte Kopie auf, die nur die Displaysperre Ihres Telefons öffnet. Es gibt keine LedgerZero-Server, kein Konto, kein Tracking und keine Analyse.';

  @override
  String get faqSyncQ => 'Wie teilen mein Partner und ich ein Budget?';

  @override
  String get faqSyncA =>
      'Öffnen Sie Einstellungen > Synchronisierung und koppeln Sie die Telefone über WLAN, indem Sie einen QR-Code scannen. Die beiden Telefone synchronisieren, sobald beide im selben WLAN sind und LedgerZero geöffnet ist; dazwischen arbeitet jedes für sich. Das Kapitel „LedgerZero zu zweit nutzen“ im Benutzerhandbuch erklärt die Einzelheiten.';

  @override
  String get faqOfflineQ => 'Funktioniert die App offline?';

  @override
  String get faqOfflineA =>
      'Ja. Alles funktioniert offline. Die Synchronisierung holt Änderungen automatisch nach, sobald Sie wieder online sind.';

  @override
  String get faqBackupQ => 'Wie funktionieren Sicherungen?';

  @override
  String get faqBackupA =>
      'Unter Einstellungen > Sicherung & Export erstellen Sie eine Sicherungsdatei, die immer mit einem Sicherungspasswort Ihrer Wahl verschlüsselt ist; mit „Speichern unter…“ legen Sie sie an einem anderen Ort ab (Computer, USB-Stick, Cloud-Ordner). Ohne dieses Passwort lässt sich die Sicherung nicht wiederherstellen. Ist die Android-Sicherung eingeschaltet, kommt das Budget auch damit auf ein neues Telefon. CSV- und JSON-Exporte sind lesbare Kopien und nicht verschlüsselt.';

  @override
  String get faqImportQ =>
      'Kann ich Daten aus YNAB oder von meiner Bank übernehmen?';

  @override
  String get faqImportA =>
      'Ja. Einstellungen > YNAB-Migration übernimmt CSV-Exporte aus nYNAB und Budgets aus YNAB 4. Einstellungen > CSV importieren liest den CSV-Export Ihrer Bank.';

  @override
  String get guideStartTitle => 'Erste Schritte';

  @override
  String get guideStartBody =>
      'LedgerZero arbeitet nach dem Umschlagprinzip: Bevor Sie Geld ausgeben, geben Sie ihm eine Aufgabe, indem Sie es einer Kategorie zuweisen. Legen Sie das Konto an, auf dem Ihr Geld liegt, tragen Sie Ihr Gehalt ein und budgetieren Sie, bis „Zu budgetieren“ bei null steht. Die ⓘ-Schaltflächen in der App erklären jeden Teil dort, wo Sie ihn brauchen.';

  @override
  String get guideAccountsTitle => 'Konten';

  @override
  String get guideAccountsBody =>
      'Legen Sie jedes Konto mit seinem aktuellen Saldo an. Konten im Budget (Girokonto, Bargeld, Kreditkarten) enthalten das Geld, das Sie budgetieren. Spar-, Depot- und Rentenkonten bleiben meist außerhalb des Budgets: Sie zählen nur zum Nettovermögen. Die Kontoart bestimmt das Symbol und ob ein neues Konto im Budget beginnt.';

  @override
  String get guideBudgetTitle => 'Budgetieren';

  @override
  String get guideBudgetBody =>
      'Tippen Sie im Budget auf den budgetierten Betrag einer Kategorie, um ihr Geld zuzuweisen, bis „Zu budgetieren“ bei null steht. Einnahmen ohne Kategorie erhöhen „Zu budgetieren“; tragen Sie Ihr Gehalt als regelmäßige Einnahme ein, um zu sehen, was kommt. Jede Kategorie behält, was übrig ist, von Monat zu Monat. Ein neuer Monat beginnt leer: Füllen Sie ihn wie den Vormonat oder aus einer Vorlage, von Hand oder automatisch. Geld, das am Monatsende nicht budgetiert ist, wird im nächsten Monat zum Sparen angeboten.';

  @override
  String get guideTransactionsTitle => 'Transaktionen';

  @override
  String get guideTransactionsBody =>
      'Erfassen Sie jede Ausgabe mit Empfänger und Kategorie; sie verringert den verfügbaren Betrag der Kategorie. Mit der Schnelleingabe tippen Sie eine Transaktion in einer Zeile ein, Regeln kategorisieren automatisch, und mit Kartenbenachrichtigungen kommen Zahlungen aus Ihrer Banking-App als Transaktionen zum Bestätigen an.';

  @override
  String get guideOverspendingTitle => 'Überzogene Kategorien';

  @override
  String get guideOverspendingBody =>
      'Wird der verfügbare Betrag einer Kategorie rot, haben Sie mehr ausgegeben als budgetiert. Verschieben Sie Geld aus einer anderen Kategorie, um das auszugleichen.';

  @override
  String get guideReconcileTitle => 'Abgleichen';

  @override
  String get guideReconcileBody =>
      'Gleichen Sie ein Konto ab und zu mit Ihrem Kontoauszug ab: über „Konto abgleichen“ auf der Kontoseite. Gebuchte Transaktionen werden als abgeglichen markiert, eine Differenz wird als Ausgleichsbuchung erfasst.';

  @override
  String get next => 'Weiter';

  @override
  String get getStarted => 'Los geht\'s';

  @override
  String get onbWelcomeTagline =>
      'Privates Budgetieren, das auf Ihrem Gerät bleibt';

  @override
  String get onbWelcomeBody =>
      'Behalten Sie Ihr Geld mit dem Umschlagprinzip im Griff: ohne Registrierung, ohne Server, ohne Tracking.';

  @override
  String get onbBenefitsTitle => 'Warum LedgerZero?';

  @override
  String get onbBenefitPriceTitle => 'Kein Abo';

  @override
  String get onbBenefitPriceBody => 'Einmal kaufen, keine laufenden Gebühren.';

  @override
  String get onbBenefitDataTitle => 'Ihre Daten bleiben bei Ihnen';

  @override
  String get onbBenefitDataBody =>
      'Auf Ihrem Telefon gespeichert. Kein Konto, keine LedgerZero-Server.';

  @override
  String get onbBenefitOfflineTitle => 'Funktioniert offline';

  @override
  String get onbBenefitOfflineBody =>
      'Alles funktioniert ohne Internetverbindung. Kein Server nötig.';

  @override
  String get onbPrivacyTitle => 'Ihre Daten, Ihr Gerät';

  @override
  String get onbPrivacyIntro => 'Datenschutz ab Werk. Das heißt:';

  @override
  String get onbPrivacyNoTracking =>
      'Kein Tracking, keine Analyse, keine Telemetrie.';

  @override
  String get onbPrivacyEncrypted =>
      'Sicherungen und Sync-Dateien werden mit Ihrem Passwort bzw. Ihrer Passphrase verschlüsselt.';

  @override
  String get onbPrivacyOwnCloud =>
      'Wir sehen Ihre Finanzdaten nie. Die Synchronisierung läuft Ende-zu-Ende-verschlüsselt direkt zwischen Ihren Telefonen über Ihr WLAN. Ist die Android-Sicherung eingeschaltet, bewahrt sie eine Ende-zu-Ende-verschlüsselte Kopie auf, die nur Ihre Displaysperre öffnet.';

  @override
  String get budgetBasicsTitle => 'Budget-Grundlagen';

  @override
  String get budgetBasicsHeadline => 'Geben Sie jedem Euro eine Aufgabe';

  @override
  String get budgetBasicsBody1 =>
      'LedgerZero arbeitet nach dem Umschlagprinzip. Stellen Sie sich Umschläge für Miete, Lebensmittel und Freizeit vor: Wenn Ihr Gehalt kommt, verteilen Sie das Geld auf diese Umschläge.';

  @override
  String get budgetBasicsBody2 =>
      'Ist ein Umschlag leer, geben Sie in dieser Kategorie nichts mehr aus oder holen Geld aus einem anderen Umschlag.';

  @override
  String get budgetBasicsTipZeroTitle => 'Alles verplant';

  @override
  String get budgetBasicsTipZeroBody =>
      'Verteilen Sie Geld, bis „Zu budgetieren“ bei null steht.';

  @override
  String get budgetBasicsTipFlexTitle => 'Flexibel bleiben';

  @override
  String get budgetBasicsTipFlexBody =>
      'Zu viel ausgegeben? Kein Problem: Verschieben Sie Geld aus einer anderen Kategorie.';

  @override
  String get categoryGroupRequired => 'Bitte wählen Sie eine Kategoriegruppe';

  @override
  String categoryUsage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Transaktionen verwendet',
      one: 'In 1 Transaktion verwendet',
      zero: 'In keiner Transaktion verwendet',
    );
    return '$_temp0';
  }

  @override
  String get nameRequired => 'Bitte geben Sie einen Namen ein';

  @override
  String get categoryTipsTitle => 'Tipps für Kategorien';

  @override
  String get categoryTipsBody =>
      '• Fassen Sie ähnliche Ausgaben zusammen (z. B. Wohnen, Lebensmittel).\n• Blenden Sie eine Kategorie aus, statt sie zu löschen, damit ihr Verlauf erhalten bleibt.\n• Symbole oder Emojis helfen, Kategorien schnell zu erkennen.\n• Einfach anfangen: Beginnen Sie mit groben Kategorien und teilen Sie sie bei Bedarf später auf.';

  @override
  String get moveMoneySameCategory =>
      'Quell- und Zielkategorie müssen verschieden sein';

  @override
  String get selectCategoryRequired => 'Bitte wählen Sie eine Kategorie';

  @override
  String get calculatorBackspace => 'Letzte Ziffer löschen';

  @override
  String get skipToContent => 'Zum Inhalt springen';

  @override
  String get payeeMatchesSection => 'Treffer';

  @override
  String get payeeSimilarSection => 'Ähnlich';

  @override
  String payeeSimilarity(int percent) {
    return '$percent % Übereinstimmung';
  }

  @override
  String payeeNoResults(String query) {
    return 'Keine Empfänger für „$query“ gefunden';
  }

  @override
  String get reportPdfDataColumn => 'Daten';

  @override
  String reportPdfCreatedOn(String date) {
    return 'Erstellt am $date';
  }

  @override
  String get reportPdfFooter => 'Erstellt mit LedgerZero';

  @override
  String reportPdfPageOf(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String reportShareText(String title) {
    return 'LedgerZero-Bericht: $title';
  }

  @override
  String get reportIncomeSeries => 'Einnahmen';

  @override
  String get reportExpenseSeries => 'Ausgaben';

  @override
  String get csvFileEmpty => 'Die CSV-Datei enthält keine Daten.';

  @override
  String fileSizeKb(double size) {
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString KB';
  }

  @override
  String get csvIssueDateNotMapped => 'Wählen Sie die Spalte mit dem Datum.';

  @override
  String get csvIssueAmountNotMapped => 'Wählen Sie die Spalte mit dem Betrag.';

  @override
  String get csvIssueColumnsMissing =>
      'Die gewählten Spalten gibt es in dieser Datei nicht.';

  @override
  String csvIssueInvalidDates(int count, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen haben ein Datum, das nicht zum Format $format passt.',
      one: '1 Zeile hat ein Datum, das nicht zum Format $format passt.',
    );
    return '$_temp0';
  }

  @override
  String csvIssueInvalidAmounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen haben unlesbare Beträge und werden übersprungen.',
      one: '1 Zeile hat einen unlesbaren Betrag und wird übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String csvIssueDateOutliers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Datumsangaben weichen stark von den anderen ab. Bitte prüfen Sie sie in der Übersicht.',
      one:
          '1 Datum weicht stark von den anderen ab. Bitte prüfen Sie es in der Übersicht.',
    );
    return '$_temp0';
  }

  @override
  String labelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String integerValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get transactionsShareText => 'LedgerZero-Transaktionen (CSV)';

  @override
  String get payeesShareText => 'LedgerZero-Empfänger (CSV)';

  @override
  String get dataExportShareText => 'LedgerZero-Datenexport (JSON)';

  @override
  String get rulesShareText => 'LedgerZero-Regeln';

  @override
  String get seedGroupImmediate => 'Laufende Fixkosten';

  @override
  String get seedCatRent => 'Miete/Kredit';

  @override
  String get seedCatElectric => 'Strom';

  @override
  String get seedCatWater => 'Wasser';

  @override
  String get seedCatInternet => 'Internet & Telefon';

  @override
  String get seedCatGroceries => 'Lebensmittel';

  @override
  String get seedCatTransportation => 'Mobilität';

  @override
  String get seedGroupTrueExpenses => 'Unregelmäßige Ausgaben';

  @override
  String get seedCatMedical => 'Gesundheit';

  @override
  String get seedCatAutoMaintenance => 'Auto-Werkstatt';

  @override
  String get seedCatHomeMaintenance => 'Reparaturen Wohnung';

  @override
  String get seedCatInsurance => 'Versicherungen';

  @override
  String get seedCatSubscriptions => 'Abos & Software';

  @override
  String get seedGroupDebt => 'Kredite & Schulden';

  @override
  String get seedCatStudentLoan => 'Studienkredit';

  @override
  String get seedCatCarPayment => 'Autokredit';

  @override
  String get seedCatCreditCard => 'Kreditkarte';

  @override
  String get seedGroupQualityOfLife => 'Lebensqualität';

  @override
  String get seedCatVacation => 'Urlaub';

  @override
  String get seedCatFitness => 'Sport & Fitness';

  @override
  String get seedCatEducation => 'Bildung';

  @override
  String get seedCatDiningOut => 'Essen gehen';

  @override
  String get seedCatEntertainment => 'Freizeit';

  @override
  String get seedGroupFun => 'Vergnügen';

  @override
  String get seedCatGaming => 'Spiele';

  @override
  String get seedCatMusic => 'Musik';

  @override
  String get seedCatFunMoney => 'Taschengeld';

  @override
  String get syncFieldName => 'Name';

  @override
  String importUnmatchedCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen nennen eine Kategorie, die es nicht gibt. Sie werden ohne Kategorie importiert, sofern keine Regel und keine Standardkategorie des Empfängers eine zuweist.',
      one:
          '1 Zeile nennt eine Kategorie, die es nicht gibt. Sie wird ohne Kategorie importiert, sofern keine Regel und keine Standardkategorie des Empfängers eine zuweist.',
    );
    return '$_temp0';
  }

  @override
  String importCategoryNotFound(String name) {
    return 'Kategorie „$name“ nicht gefunden – ohne Kategorie';
  }

  @override
  String ynabImportErrorInvalidDates(String value) {
    return 'Die Datumsangaben in Register.csv passen zu keinem einheitlichen Datumsformat (MM/dd/yyyy, dd/MM/yyyy, yyyy-MM-dd oder dd.MM.yyyy). Erstes unlesbares Datum: „$value“. Exportieren Sie das Budget erneut aus YNAB oder korrigieren Sie die Datumsspalte.';
  }

  @override
  String get ynabImportCurrency => 'Währung der importierten Konten';

  @override
  String get ynabImportTrackingAccount =>
      'Tracking-Konto – wird außerhalb des Budgets importiert';

  @override
  String ynabImportTrackingSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Tracking-Konten wurden außerhalb des Budgets importiert. Umbuchungen zwischen ihnen und Ihren Budgetkonten sind verknüpft; eine Kategorie auf der Budgetseite bleibt erhalten.',
      one:
          '1 Tracking-Konto wurde außerhalb des Budgets importiert. Umbuchungen zwischen ihm und Ihren Budgetkonten sind verknüpft; eine Kategorie auf der Budgetseite bleibt erhalten.',
    );
    return '$_temp0';
  }

  @override
  String get loginResetApp => 'App zurücksetzen';

  @override
  String get loginResetAppTitle => 'LedgerZero zurücksetzen?';

  @override
  String loginResetAppBody(String word) {
    return 'LedgerZero kann die Daten auf diesem Telefon nicht öffnen. Das Zurücksetzen löscht sie zusammen mit den Einstellungen und exportierten Dateien auf diesem Gerät und startet die Einrichtung neu; anschließend können Sie eine Sicherung wiederherstellen. Automatische Sicherungen auf diesem Telefon bleiben erhalten. Dies kann nicht rückgängig gemacht werden. Geben Sie zur Bestätigung $word ein.';
  }

  @override
  String get loginResetConfirmWord => 'ZURÜCKSETZEN';

  @override
  String get loginResetConfirmLabel => 'Bestätigungswort';

  @override
  String get amountMustNotBeZero => 'Der Betrag darf nicht null sein.';

  @override
  String get budgetLastMonthSpent => 'Ausgaben des Vormonats budgetieren';

  @override
  String get moveMoneyDone => 'Betrag verschoben';

  @override
  String get accountOnBudgetLabel => 'Im Budget berücksichtigen';

  @override
  String get accountOnBudgetHelper =>
      'Ein: Saldo und Buchungen zählen zu „Zu budgetieren“. Für Ersparnisse oder Geldanlagen ausschalten, die Sie nicht budgetieren möchten.';

  @override
  String get accountOffBudgetHelper =>
      'Aus: nicht budgetiert. Der Saldo zählt nur zu Ihrem Nettovermögen, wie bei Ersparnissen und Geldanlagen üblich.';

  @override
  String get accountOnBudgetChangeTitle => 'Budget ändern?';

  @override
  String get accountOnBudgetChangeOff =>
      'Saldo und Buchungen dieses Kontos zählen in keinem Monat mehr zu „Zu budgetieren“. Umbuchungen zwischen diesem Konto und Ihren Budgetkonten bringen Geld aus dem Budget heraus oder hinein.';

  @override
  String get accountOnBudgetChangeOn =>
      'Saldo und Buchungen dieses Kontos zählen in jedem Monat wieder zu „Zu budgetieren“.';

  @override
  String get accountOffBudgetBadge => 'Außerhalb des Budgets';

  @override
  String get offBudgetTransactionHint =>
      'Dieses Konto ist außerhalb des Budgets: Seine Buchungen ändern weder Kategorien noch „Zu budgetieren“.';

  @override
  String get homeBalanceInBudget => 'Auf Budgetkonten';

  @override
  String homeBalancePage(int page, int pages) {
    return '$page von $pages';
  }

  @override
  String get homeBalanceNext => 'Nächste Summe anzeigen';

  @override
  String get transferCategoryHint =>
      'Optional. Ohne Kategorie wird der Betrag „Zu budgetieren“ entnommen bzw. gutgeschrieben.';

  @override
  String get seedGroupSavings => 'Sparen & Geldanlage';

  @override
  String get seedCatStocks => 'Aktien & ETFs';

  @override
  String get seedCatCrypto => 'Krypto';

  @override
  String get seedCatBonds => 'Anleihen';

  @override
  String get seedCatRetirement => 'Altersvorsorge';

  @override
  String get savingsOfferTitle => 'Geld zurücklegen?';

  @override
  String get savingsOfferBody =>
      'Fügen Sie eine Gruppe „Sparen & Geldanlage“ hinzu: Sparen, Aktien & ETFs, Krypto, Anleihen und Altersvorsorge. Budgetieren Sie dort, was Sie jeden Monat auf Spar- und Anlagekonten überweisen. Führen Sie diese Konten außerhalb des Budgets („Im Budget berücksichtigen“ aus): Ihre Salden zählen dann nur zum Vermögen.';

  @override
  String get savingsOfferAdd => 'Kategorien hinzufügen';

  @override
  String get savingsOfferDismiss => 'Nein, danke';

  @override
  String get savingsOfferAdded =>
      'Kategorien für Sparen & Geldanlage hinzugefügt';

  @override
  String get seedCatSavings => 'Sparen';

  @override
  String get cardNotifications => 'Kartenbenachrichtigungen';

  @override
  String get cardNotificationsSubtitle =>
      'Kartenzahlungen aus den Benachrichtigungen Ihrer Bank-App übernehmen';

  @override
  String get cardNotificationsIntro =>
      'LedgerZero kann Zahlungsbenachrichtigungen Ihrer Bank-, Karten- oder Wallet-Apps lesen und jede Zahlung als Transaktion zur Prüfung anlegen. Gelesen werden nur die Apps, die Sie hier auswählen; Benachrichtigungen aller anderen Apps werden ignoriert. Alles bleibt auf diesem Gerät.';

  @override
  String get cardNotificationsAccessTitle => 'Zugriff auf Benachrichtigungen';

  @override
  String get cardNotificationsAccessGranted => 'Erteilt';

  @override
  String get cardNotificationsAccessMissing =>
      'Nicht erteilt: Es wird nichts erfasst';

  @override
  String get cardNotificationsGrantAccess => 'Zugriff erteilen';

  @override
  String get cardNotificationsManageAccess =>
      'In den Systemeinstellungen verwalten';

  @override
  String get cardNotificationsDisclosureTitle =>
      'LedgerZero Benachrichtigungen lesen lassen?';

  @override
  String get cardNotificationsDisclosureBody =>
      'Android fragt Sie gleich, ob LedgerZero auf Benachrichtigungen zugreifen darf. Android erteilt diesen Zugriff für alle Apps, LedgerZero liest aber nur Benachrichtigungen der Bank-, Karten- oder Wallet-Apps, die Sie auswählen. Deren Titel und Text bleiben verschlüsselt auf diesem Gerät: 30 Tage unter „Erfasste Benachrichtigungen“, damit Sie eine Zahlung erneut hinzufügen können, und bis zu 90 Tage, solange eine auf die Buchung wartet (zum Beispiel, solange LedgerZero Pro nicht aktiv ist). Aus einer Zahlung bucht LedgerZero Betrag, Händler und Datum; findet es keinen Händler, wird eine Zeile des Textes zur Notiz, die die WLAN-Synchronisierung mit Ihrem gekoppelten Handy teilt. Sonst werden Benachrichtigungen nirgendwohin gesendet. Sie können den Zugriff jederzeit in den Systemeinstellungen widerrufen.';

  @override
  String get cardNotificationsContinue => 'Zustimmen';

  @override
  String get cardNotificationsAppsTitle => 'Apps';

  @override
  String get cardNotificationsNoApps => 'Noch keine Apps ausgewählt.';

  @override
  String get cardNotificationsAddApp => 'App hinzufügen';

  @override
  String get cardNotificationsAccountMissing =>
      'Kein Konto gewählt: Zahlungen warten hier';

  @override
  String cardNotificationsRemoveApp(String app) {
    return '$app nicht mehr beobachten';
  }

  @override
  String get cardNotificationsPickAppTitle => 'App auswählen';

  @override
  String get cardNotificationsPickAppHint =>
      'Apps mit sichtbarer Benachrichtigung, Apps mit kürzlichen Benachrichtigungen und installierte Bank-Apps.';

  @override
  String get cardNotificationsNoCandidates =>
      'Keine Apps gefunden. Lassen Sie eine Benachrichtigung Ihrer Bank-App in der Benachrichtigungsleiste und versuchen Sie es erneut.';

  @override
  String get cardNotificationsOriginActive => 'Benachrichtigung sichtbar';

  @override
  String get cardNotificationsOriginRecent => 'Kürzlich benachrichtigt';

  @override
  String get cardNotificationsOriginKnown => 'Bank- oder Wallet-App';

  @override
  String cardNotificationsPickAccountTitle(String app) {
    return 'Zahlungen aus $app buchen auf';
  }

  @override
  String get cardNotificationsNoAccounts => 'Legen Sie zuerst ein Konto an.';

  @override
  String get cardNotificationsHeldTitle => 'Wartet auf Sie';

  @override
  String get cardNotificationsHeldUnreadable => 'Kein Betrag gefunden';

  @override
  String get cardNotificationsHeldNoAccount =>
      'Kein Konto für diese App gewählt';

  @override
  String get cardNotificationsHeldForeignCurrency =>
      'Andere Währung als das Konto';

  @override
  String get cardNotificationsAddManually => 'Hinzufügen';

  @override
  String get cardNotificationsDismiss => 'Verwerfen';

  @override
  String get cardNotificationsHowItWorksTitle => 'So funktioniert es';

  @override
  String get cardNotificationsHowItWorks =>
      'Erfasste Zahlungen erscheinen unter Transaktionen als nicht genehmigt. Wischen Sie nach links, um eine zu genehmigen, oder tippen Sie darauf, um sie zu korrigieren. Zahlungen, die erfasst werden, während LedgerZero geschlossen ist, werden beim nächsten Start hinzugefügt. Abgelehnte Zahlungen, Codes und Kontostandsmeldungen werden übersprungen. Unter „Erfasste Benachrichtigungen“ finden Sie die letzten 30 Tage und können eine übersprungene oder gelöschte Zahlung erneut hinzufügen.';

  @override
  String cardNotificationsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kartenzahlungen hinzugefügt',
      one: '1 Kartenzahlung hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get cardNotificationsLogTitle => 'Erfasste Benachrichtigungen';

  @override
  String get cardNotificationsLogSubtitle =>
      'Übersprungene oder gelöschte Zahlungen erneut hinzufügen (letzte 30 Tage)';

  @override
  String get cardNotificationsLogIntro =>
      'Benachrichtigungen der beobachteten Apps, 30 Tage verschlüsselt auf diesem Gerät gespeichert. Wählen Sie Zahlungen aus, um sie erneut als Transaktionen zur Prüfung hinzuzufügen. Benachrichtigungen von vor dem Hinzufügen einer App können nicht gelesen werden.';

  @override
  String get cardNotificationsLogAllApps => 'Alle Apps';

  @override
  String get cardNotificationsLogToday => 'Heute';

  @override
  String get cardNotificationsLogLast7Days => 'Letzte 7 Tage';

  @override
  String get cardNotificationsLogLast30Days => 'Letzte 30 Tage';

  @override
  String get cardNotificationsLogPickDates => 'Zeitraum wählen';

  @override
  String get cardNotificationsLogEmpty =>
      'In diesem Zeitraum wurde nichts erfasst.';

  @override
  String get cardNotificationsLogSelectAll => 'Alle auswählen';

  @override
  String cardNotificationsLogAddSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hinzufügen',
      zero: 'Hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get cardNotificationsStatusAdded => 'Hinzugefügt';

  @override
  String get cardNotificationsStatusAddedDeleted =>
      'Hinzugefügt, die Transaktion wurde inzwischen gelöscht';

  @override
  String cardNotificationsStatusSkipped(String phrase) {
    return 'Übersprungen: enthält „$phrase“';
  }

  @override
  String get cardNotificationsStatusSkippedBalance =>
      'Übersprungen: sieht nach einer Kontostandsmeldung aus';

  @override
  String get cardNotificationsStatusDismissed => 'Verworfen';

  @override
  String get cardNotificationsStatusFound =>
      'Wurde beim Hinzufügen der App angezeigt';

  @override
  String get cardNotificationsLikelyDuplicate =>
      'Eine Transaktion mit diesem Betrag gibt es schon';

  @override
  String cardNotificationsShowingFound(int count, String app) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Benachrichtigungen von $app wurden bereits angezeigt.',
      one: '1 Benachrichtigung von $app wurde bereits angezeigt.',
    );
    return '$_temp0';
  }

  @override
  String get cardNotificationsReview => 'Ansehen';

  @override
  String get appLockTitle => 'App-Sperre';

  @override
  String get appLockSubtitle =>
      'Beim Öffnen von LedgerZero nach Fingerabdruck, Gesicht oder Displaysperre fragen';

  @override
  String get appLockNeedsScreenLock =>
      'Richten Sie in den Android-Einstellungen eine Displaysperre ein, um die App-Sperre zu nutzen.';

  @override
  String get appLockPromptTitle => 'LedgerZero entsperren';

  @override
  String get appLockPromptSubtitle =>
      'Mit Fingerabdruck, Gesicht oder Displaysperre';

  @override
  String get appLockTurnedOffNoScreenLock =>
      'Dieses Telefon hat keine Displaysperre mehr, daher wurde die App-Sperre ausgeschaltet.';

  @override
  String get lockScreenTitle => 'LedgerZero ist gesperrt';

  @override
  String get setupDeviceHeading => 'Ihre Daten bleiben auf diesem Telefon';

  @override
  String get setupDeviceExplanation =>
      'Ihr Budget wird auf diesem Telefon gespeichert, im privaten App-Speicher von LedgerZero, geschützt durch Android und Ihre Displaysperre. Es gibt kein Konto, keinen LedgerZero-Server und kein Tracking. Ist die Android-Sicherung eingeschaltet, bewahrt Android eine Ende-zu-Ende-verschlüsselte Kopie auf, die nur die Displaysperre dieses Telefons öffnet. Die App-Sperre kann zusätzlich nach Fingerabdruck, Gesicht oder Geräte-PIN fragen.';

  @override
  String get providerLocalWifi => 'Heim-WLAN (Telefon zu Telefon)';

  @override
  String get lanSyncTitle => 'WLAN-Synchronisierung';

  @override
  String get lanSetupExplanation =>
      'Teilen Sie ein Budget mit einem zweiten Telefon, zum Beispiel dem Ihres Partners, direkt über Ihr WLAN: ohne Konto und ohne Server dazwischen. Die Telefone synchronisieren, sobald beide im selben WLAN sind und LedgerZero geöffnet ist.';

  @override
  String get lanStart => 'Auf diesem Telefon starten';

  @override
  String get lanStartHint =>
      'Wählen Sie dies auf dem Telefon, das Ihr Budget bereits hat.';

  @override
  String get lanJoin => 'Dem anderen Telefon beitreten';

  @override
  String get lanJoinHint =>
      'Wählen Sie dies auf dem zweiten Telefon. Seine Daten werden in das gemeinsame Budget übernommen.';

  @override
  String get lanPairPhone => 'Telefon koppeln';

  @override
  String get lanShowCodeInstructions =>
      'Öffnen Sie auf dem anderen Telefon Einstellungen > Synchronisierung, wählen Sie Heim-WLAN, tippen Sie auf „Dem anderen Telefon beitreten“ und scannen Sie diesen Code. Beide Telefone müssen im selben WLAN sein und LedgerZero geöffnet haben.';

  @override
  String get lanShowCodeWarning =>
      'Dieser Code gewährt Zugriff auf Ihr Budget. Zeigen Sie ihn nur Telefonen, denen Sie vertrauen.';

  @override
  String get lanCodeTextLabel =>
      'Scannen klappt nicht? Geben Sie diesen Code auf dem anderen Telefon ein:';

  @override
  String get lanScanTitle => 'Kopplungscode scannen';

  @override
  String get lanEnterCode => 'Stattdessen Code eingeben';

  @override
  String get lanEnterCodeTitle => 'Kopplungscode';

  @override
  String get lanEnterCodeHint => 'Beginnt mit lzpair1:';

  @override
  String get lanCameraUnavailable =>
      'Die Kamera ist nicht verfügbar. Geben Sie stattdessen den Code ein.';

  @override
  String get lanJoining => 'Verbindung zum anderen Telefon wird hergestellt…';

  @override
  String get lanStarted =>
      'Die WLAN-Synchronisierung ist an. Koppeln Sie ein zweites Telefon, um das Budget zu teilen.';

  @override
  String get lanJoined => 'Gekoppelt. Das Budget wird jetzt geteilt.';

  @override
  String get lanInvalidCode => 'Das ist kein LedgerZero-Kopplungscode.';

  @override
  String get lanPhoneNotFound =>
      'Das andere Telefon ist nicht erreichbar. Prüfen Sie, ob beide Telefone im selben WLAN sind, ob LedgerZero auf dem anderen Telefon geöffnet ist, ob das Netzwerk Verbindungen zwischen Geräten zulässt (Gast- und manche Mesh-Netze blockieren das) und ob beide Uhren auf automatische Zeit eingestellt sind.';

  @override
  String get lanSetupFailed =>
      'Die WLAN-Synchronisierung konnte nicht eingerichtet werden.';

  @override
  String get lanPeersTitle => 'Gekoppelte Telefone';

  @override
  String get lanNoPeers => 'Noch kein Telefon gekoppelt.';

  @override
  String lanPeerLastSync(String time) {
    return 'Zuletzt synchronisiert $time';
  }

  @override
  String get lanPeerNeverSynced => 'Noch nicht synchronisiert';

  @override
  String get lanTurnOff => 'WLAN-Synchronisierung ausschalten';

  @override
  String get syncErrorPairingMismatch =>
      'Dieses und das andere Telefon wurden mit unterschiedlichen Codes gekoppelt. Schalten Sie die WLAN-Synchronisierung auf diesem Telefon aus und koppeln Sie es erneut.';

  @override
  String get budgetIncomeLabel => 'Einkommen';

  @override
  String budgetIncomeReceived(String amount) {
    return '$amount erhalten';
  }

  @override
  String budgetIncomeExpected(String amount, String date) {
    return '$amount erwartet, nächste Zahlung am $date';
  }

  @override
  String get budgetIncomeNone => 'keines in diesem Monat';

  @override
  String get budgetIncomeAddPrompt =>
      'Fügen Sie Ihr Gehalt hinzu, um es jeden Monat zu budgetieren';

  @override
  String get budgetIncomeAddButton => 'Gehalt hinzufügen';

  @override
  String get salaryPromptTitle => 'Gehalt hinzufügen?';

  @override
  String get salaryPromptBody =>
      'Einmal eingerichtet, landet es an jedem Zahltag in „Zu budgetieren“, bereit zur Verteilung auf Ihre Kategorien. Den erwarteten Betrag sehen Sie für jeden Monat schon im Voraus.';

  @override
  String get salaryPromptDismiss => 'Nicht jetzt';

  @override
  String get firstAccountSalaryTitle => 'Wann bekommen Sie Ihr Gehalt?';

  @override
  String newMonthTitle(String month, String previous) {
    return '$month wie $previous beginnen?';
  }

  @override
  String newMonthBody(String total, String tbb) {
    return '$total in denselben Kategorien. Danach zu budgetieren: $tbb.';
  }

  @override
  String newMonthFill(String previous) {
    return 'Wie $previous füllen';
  }

  @override
  String get newMonthTemplate => 'Vorlage verwenden';

  @override
  String get newMonthDismiss => 'Nicht jetzt';

  @override
  String newMonthFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien gefüllt',
      one: '1 Kategorie gefüllt',
    );
    return '$_temp0';
  }

  @override
  String get autoFillTitle => 'Neue Monate automatisch füllen';

  @override
  String get autoFillMenu => 'Automatisch füllen…';

  @override
  String get autoFillExplanation =>
      'Beim ersten Öffnen eines neuen Monats erhalten die noch leeren Kategorien diese Beträge, sobald „Zu budgetieren“ sie deckt: Der Monat beginnt nie im Minus, und der Budget-Bildschirm zeigt bis zum Gehaltseingang, was noch fehlt. Selbst gesetzte Beträge werden nie überschrieben, auch nicht vom gekoppelten Telefon. Gilt ab dem nächsten Monat.';

  @override
  String get autoFillOff => 'Aus';

  @override
  String get autoFillPrevious => 'Wie im Vormonat';

  @override
  String autoFillTemplate(String name) {
    return 'Vorlage: $name';
  }

  @override
  String autoFillNoteTitle(String month) {
    return '$month wurde automatisch gefüllt';
  }

  @override
  String autoFillNoteBody(String total, String source) {
    return '$total aus $source. Beträge wie gewohnt ändern.';
  }

  @override
  String get autoFillUndone => 'Automatisches Budget rückgängig gemacht';

  @override
  String get accountTypeInvestment => 'Geldanlage';

  @override
  String accountReleaseIntro(String amount) {
    return '$amount auf diesem Konto verlassen Ihr Budget. Dafür budgetiertes Geld freigeben:';
  }

  @override
  String accountReleaseAmount(String amount) {
    return '$amount freigeben';
  }

  @override
  String accountReleased(String amount) {
    return '$amount zurück in „Zu budgetieren“';
  }

  @override
  String leftoverTitle(String amount, String previous) {
    return '$amount aus $previous wurden nicht budgetiert';
  }

  @override
  String leftoverBody(String month) {
    return 'Das Geld ist weiter in „Zu budgetieren“ für $month. Fürs Sparen budgetieren?';
  }

  @override
  String get leftoverAssign => 'Fürs Sparen budgetieren…';

  @override
  String leftoverKeep(String month) {
    return 'Für $month behalten';
  }

  @override
  String leftoverAssigned(String amount, String category) {
    return '$amount für $category budgetiert';
  }

  @override
  String get accountPersonalLabel => 'Persönlich';

  @override
  String get accountPersonalHelper =>
      'Nur Sie sehen die Buchungen. Ein Partner, mit dem Sie synchronisieren, sieht nur Name und Saldo. Buchungen eines persönlichen Kontos bleiben auf diesem Telefon und sind nur in den Sicherungen dieses Telefons enthalten; sie werden nie an Ihren Partner übertragen. Sichern Sie regelmäßig.';

  @override
  String get accountPersonalSynced =>
      'Dieses Konto ist bereits mit Ihrem Partner geteilt und die Synchronisierung ist eingerichtet, daher kann es nicht persönlich werden. Trennen Sie zuerst die Synchronisierung (Einstellungen > Sync), wenn Sie das wirklich möchten; Ihr Partner behält die bisher übertragenen Buchungen.';

  @override
  String get accountOnBudgetPersonal =>
      'Persönliche Konten bleiben außerhalb des Budgets.';

  @override
  String get accountShareTitle => 'Mit Ihrem Partner teilen?';

  @override
  String get accountShareBody =>
      'Die Buchungen werden auf das Telefon Ihres Partners synchronisiert, und Ihr Partner kann sie auch ändern. Das Konto kann danach nicht wieder persönlich werden.';

  @override
  String get accountShareAction => 'Teilen';

  @override
  String get accountPersonalBadge => 'Persönlich';

  @override
  String get accountPartnerBadge => 'Partner';

  @override
  String get accountsPartnerSection => 'Konten Ihres Partners';

  @override
  String get netWorthShared => 'Gemeinsam';

  @override
  String get netWorthMine => 'Meins';

  @override
  String get netWorthPartner => 'Partner';

  @override
  String get accountPartnerTitle => 'Persönliches Konto Ihres Partners';

  @override
  String get accountPartnerBody =>
      'Die Buchungen bleiben auf dem Telefon Ihres Partners. Der Saldo wird aktualisiert, sobald dessen Telefon synchronisiert.';

  @override
  String get txPartnerAccount =>
      'Das gehört zum persönlichen Konto Ihres Partners. Ihr Partner kann es auf seinem Telefon ändern.';

  @override
  String get accountBalanceLabel => 'Saldo';

  @override
  String helpInfoTooltip(String topic) {
    return 'Über: $topic';
  }

  @override
  String get helpOpenGuide => 'Benutzerhandbuch öffnen';

  @override
  String get helpHowTo => 'So geht es';

  @override
  String get helpShowMe => 'Zeig es mir';

  @override
  String get helpSavingTitle => 'Sparen und Geldanlage';

  @override
  String get helpSavingBody =>
      'Halten Sie Ersparnisse und Geldanlagen auf eigenen Konten außerhalb des Budgets. Das Budget bestimmt, wie viel jeden Monat dorthin geht: Budgetieren Sie den Betrag in einer Kategorie von „Sparen & Geldanlage“ und bewegen Sie das Geld dann mit einer Umbuchung, die diese Kategorie verwendet.';

  @override
  String get helpSavingSteps =>
      'Budgetieren Sie den Betrag, zum Beispiel 500 in „Aktien & ETFs“.\nLegen Sie eine Umbuchung von Ihrem Budgetkonto (zum Beispiel dem Girokonto) auf das Depot- oder Sparkonto an.\nWählen Sie „Aktien & ETFs“ als Kategorie. Die Kategorie ist ausgegeben, das Depot wächst, und „Zu budgetieren“ bleibt gleich.\nKursgewinne, Dividenden und Gebühren im Depot brauchen keine Kategorie.';

  @override
  String get helpTbbTitle => 'Zu budgetieren';

  @override
  String get helpTbbBody =>
      'Geld auf Ihren Budgetkonten, das noch keine Aufgabe hat. Einnahmen ohne Kategorie erhöhen den Betrag, Geld, das Sie einer Kategorie zuweisen, verringert ihn. Ziel ist null: Dann hat jeder Euro eine Aufgabe.';

  @override
  String get helpTbbSteps =>
      'Negativ heißt: Sie haben mehr budgetiert, als Sie haben. Verringern Sie eine Kategorie, bis wieder null erreicht ist.\nWas am Monatsende übrig ist, geht in den nächsten Monat über und kann dort budgetiert werden.\nKonten außerhalb des Budgets, etwa Sparkonto oder Depot, zählen hier nicht.';

  @override
  String get helpNewMonthTitle => 'Einen neuen Monat füllen';

  @override
  String get helpNewMonthBody =>
      'Ein neuer Monat beginnt leer. Füllen Sie ihn wie den Vormonat oder aus einer Vorlage, von Hand oder jeden Monat automatisch (Budget-Menü ⋮, „Automatisch füllen…“).';

  @override
  String get helpNewMonthSteps =>
      'Nur leere Kategorien werden gefüllt; Beträge, die Sie schon gesetzt haben, bleiben.\nDas automatische Füllen wartet, bis „Zu budgetieren“ die Beträge deckt, damit ein Monat nie im Minus beginnt; die Karte zeigt, was noch fehlt, mit „Trotzdem füllen“.\nWas Sie von Hand ändern, hat immer Vorrang, auch wenn das Telefon Ihres Partners denselben Monat füllt.\nRückgängig direkt nach dem Füllen setzt nur Kategorien zurück, die Sie seitdem nicht geändert haben.';

  @override
  String get helpOnBudgetTitle => 'Im Budget oder außerhalb';

  @override
  String get helpOnBudgetBody =>
      'Konten im Budget enthalten das Geld, mit dem Sie planen und bezahlen: Ihr Saldo ist das, was Sie budgetieren. Konten außerhalb des Budgets zählen nur zum Nettovermögen.';

  @override
  String get helpOnBudgetSteps =>
      'Im Budget: Girokonto, Bargeld, Kreditkarten und das Konto, auf dem Ihr Gehalt eingeht.\nAußerhalb: Spar-, Depot-, Krypto- und Rentenkonten, Kredite.\nEine Rücklage auf dem Girokonto kann nicht außerhalb sein: Budgetieren Sie sie stattdessen in einer Kategorie wie „Sparen“.\nNehmen Sie ein Konto heraus, bietet die App an, dafür budgetiertes Geld freizugeben, damit „Zu budgetieren“ nicht negativ wird.';

  @override
  String get helpPersonalTitle => 'Persönliche Konten';

  @override
  String get helpPersonalBody =>
      'Für Paare, die synchronisieren: Ein persönliches Konto gehört Ihnen. Ihr Partner sieht Name und Saldo im Nettovermögen, aber nicht die Buchungen, und kann es nicht ändern.';

  @override
  String get helpPersonalSteps =>
      'Persönliche Konten sind immer außerhalb des Budgets.\nEine Umbuchung zwischen einem gemeinsamen und Ihrem persönlichen Konto wird nur mit der gemeinsamen Seite synchronisiert.\nEin Konto kann nur vor der ersten Synchronisierung persönlich werden; markieren Sie es also vor dem Koppeln. Später teilen geht jederzeit und überträgt den Verlauf.';

  @override
  String get helpAccountTypesTitle => 'Kontoarten';

  @override
  String get helpAccountTypesBody =>
      'Die Art bestimmt das Symbol und ob ein neues Konto im Budget beginnt. Spar- und Anlagekonten beginnen außerhalb des Budgets; der Schalter darunter ändert das.';

  @override
  String get helpAccountsTitle => 'Konten und Nettovermögen';

  @override
  String get helpAccountsBody =>
      'Das Nettovermögen zählt alle Konten zusammen, im Budget oder außerhalb. Synchronisieren Sie mit einem Partner, ist es das Nettovermögen Ihres Haushalts; die Zeilen darunter teilen es in gemeinsam, Ihres und das Ihres Partners auf.';

  @override
  String get helpAccountsSteps =>
      'Außerhalb des Budgets: zählt nur zum Nettovermögen.\nPersönlich: Ihres; Ihr Partner sieht nur Name und Saldo.\nPartner: die persönlichen Konten Ihres Partners, nur lesbar, mit dem Saldo, den sein Telefon zuletzt geteilt hat.';

  @override
  String get helpTransferTitle => 'Umbuchungen';

  @override
  String get helpTransferBody =>
      'Eine Umbuchung bewegt Geld zwischen zwei Ihrer Konten. Sie ist weder Einnahme noch Ausgabe.';

  @override
  String get helpTransferSteps =>
      'Zwischen zwei Budgetkonten (Girokonto zu Bargeld): keine Kategorie, im Budget ändert sich nichts.\nVon einem Budgetkonto auf eines außerhalb (Girokonto zu Depot): Wählen Sie die Kategorie, die Sie dafür budgetiert haben, zum Beispiel „Aktien & ETFs“. Ohne Kategorie kommt das Geld aus „Zu budgetieren“.\nVon außerhalb zurück ins Budget (Sparkonto zu Girokonto): Ohne Kategorie erhöht es „Zu budgetieren“.';

  @override
  String get helpSyncTitle => 'Mit einem Partner synchronisieren';

  @override
  String get helpSyncBody =>
      'Zwei Telefone können über Ihr WLAN ein Budget teilen: Sie synchronisieren direkt von Telefon zu Telefon, sobald beide im selben WLAN sind und LedgerZero geöffnet ist. Alles wird verschlüsselt, bevor es das Telefon verlässt.';

  @override
  String get helpSyncSteps =>
      'Jede Änderung wird einzeln synchronisiert. Ändern beide Telefone dasselbe, gilt die spätere Änderung; die andere erscheint unter den Konflikten, wo Sie sie behalten können.\nPersönliche Konten teilen nur Name und Saldo.\nBeide Telefone brauchen dieselbe App-Version.';

  @override
  String get helpCsvTitle => 'Eine CSV-Datei importieren';

  @override
  String get helpCsvBody =>
      'Exportieren Sie Ihre Buchungen bei Ihrer Bank als CSV-Datei. LedgerZero ordnet die Spalten anhand ihrer Namen zu; Sie können die Zuordnung vor dem Import korrigieren.';

  @override
  String get helpCsvSteps =>
      'Die erste Zeile muss die Spaltennamen enthalten: Löschen Sie alle Zeilen darüber.\nBeträge müssen in einer Spalte stehen, negativ für Ausgaben. Getrennte Soll- und Haben-Spalten werden noch nicht unterstützt.\nEntfernen Sie im Prüfschritt den Haken bei Zeilen, die Sie nicht möchten.';

  @override
  String get helpAppLockTitle => 'App-Sperre';

  @override
  String get helpAppLockBody =>
      'Die App sperrt sich mit Fingerabdruck, Gesicht oder Geräte-PIN, sobald sie die gewählte Zeit im Hintergrund war. Das Herunterziehen der Benachrichtigungen oder ein Systemdialog sperrt sie nicht, und nach dem Entsperren sind Sie wieder dort, wo Sie waren.';

  @override
  String get hintSavingsTransfer =>
      'Budgetiertes Geld bleibt auf Ihrem Girokonto, bis Sie es bewegen: Legen Sie eine Umbuchung auf Ihr Spar- oder Depotkonto an und wählen Sie diese Kategorie.';

  @override
  String get hintOffBudgetAccount =>
      'Konto angelegt. Es ist außerhalb des Budgets: Um darauf zu sparen, budgetieren Sie den Betrag in „Sparen & Geldanlage“ und legen eine Umbuchung mit dieser Kategorie an.';

  @override
  String get hintPartnerAccounts =>
      'Das sind die persönlichen Konten Ihres Partners. Sie sehen den Saldo; die Buchungen bleiben auf dem Telefon Ihres Partners.';

  @override
  String get guideTransfersTitle => 'Umbuchungen';

  @override
  String get guideTransfersBody =>
      'Eine Umbuchung bewegt Geld zwischen zwei Ihrer Konten und ist weder Einnahme noch Ausgabe. Zwischen zwei Budgetkonten braucht sie keine Kategorie und ändert im Budget nichts. Von einem Budgetkonto auf ein Konto außerhalb verlässt das Geld das Budget: Wählen Sie die Kategorie, die Sie dafür budgetiert haben, oder lassen Sie sie leer, dann kommt es aus „Zu budgetieren“. Geld, das ohne Kategorie von außerhalb zurückkommt, erhöht „Zu budgetieren“.';

  @override
  String get guideSavingTitle => 'Sparen und Geldanlage';

  @override
  String get guideSavingBody =>
      'Halten Sie Ersparnisse und Geldanlagen auf eigenen Konten außerhalb des Budgets, damit Kursschwankungen und Zinsen es nie stören. Budgetieren Sie jeden Monat, was Sie zurücklegen möchten, in „Sparen & Geldanlage“ (Sparen, Aktien & ETFs, Krypto, Anleihen, Altersvorsorge). Wenn Sie das Geld bewegen, legen Sie eine Umbuchung vom Budgetkonto auf das Sparkonto an und wählen diese Kategorie: Die Kategorie ist ausgegeben, das Sparkonto wächst und „Zu budgetieren“ bleibt gleich. Beispiel: 500 in „Aktien & ETFs“ budgetieren, dann 500 vom Girokonto auf das Depot umbuchen, mit „Aktien & ETFs“. Eine Rücklage auf dem Girokonto bleibt stattdessen in einer Kategorie wie „Sparen“, wo sie jeden Monat weiterläuft.';

  @override
  String get guidePartnerTitle => 'LedgerZero zu zweit nutzen';

  @override
  String get guidePartnerBody =>
      'Zwei Telefone können ein Budget teilen. Koppeln Sie sie unter Synchronisierung über WLAN (den QR-Code auf dem anderen Telefon scannen); sie synchronisieren, sobald beide im selben WLAN sind und LedgerZero geöffnet ist. Jede Änderung wird einzeln synchronisiert; ändern Sie beide dasselbe, gilt die spätere Änderung, und die Synchronisierung listet die andere auf. Konten, die Sie als persönlich markieren, bleiben Ihre: Ihr Partner sieht Name und Saldo im Nettovermögen, aber nicht die Buchungen. Markieren Sie ein Konto vor der ersten Synchronisierung als persönlich; teilen können Sie es auch später noch.';

  @override
  String get guideSecurityTitle => 'Sicherheit und Sicherungen';

  @override
  String get guideSecurityBody =>
      'Ihre Daten liegen auf Ihrem Telefon, im privaten App-Speicher von LedgerZero, geschützt durch Android und Ihre Displaysperre. Die App-Sperre fragt nach Fingerabdruck, Gesicht oder Geräte-PIN, wenn die App im Hintergrund war. Geht das Telefon verloren oder wird es zurückgesetzt, sind die Daten mit ihm weg, außer die Android-Sicherung ist eingeschaltet (sie bewahrt eine Ende-zu-Ende-verschlüsselte Kopie auf, bis zu etwa einen Tag alt, die Ihre Displaysperre öffnet) oder ein zweites Telefon synchronisiert. Erstellen Sie deshalb auch regelmäßig verschlüsselte Sicherungen unter Einstellungen > Sicherung & Export, speichern Sie sie an einem anderen Ort und bewahren Sie das Sicherungspasswort gut auf: Ohne es lässt sich eine Sicherung nicht wiederherstellen.';

  @override
  String get guideImportTitle => 'Importieren';

  @override
  String get guideImportBody =>
      'Einstellungen > CSV importieren liest den CSV-Export Ihrer Bank: Die erste Zeile muss die Spaltennamen enthalten, und Beträge müssen in einer Spalte stehen (negativ für Ausgaben). Spalten werden anhand ihrer Namen zugeordnet und können vor dem Import korrigiert werden. YNAB-Budgets lassen sich ebenfalls über die Einstellungen importieren.';

  @override
  String get faqLockQ => 'Was, wenn mein Fingerabdruck nicht erkannt wird?';

  @override
  String get faqLockA =>
      'Die App-Sperre akzeptiert auch die PIN, das Muster oder das Passwort Ihres Telefons, genau wie der Sperrbildschirm.';

  @override
  String get faqSavingQ => 'Wie lege ich Geld fürs Sparen oder Anlegen zurück?';

  @override
  String get faqSavingA =>
      'Lassen Sie das Spar- oder Depotkonto außerhalb des Budgets. Budgetieren Sie jeden Monat den Betrag in einer Kategorie von „Sparen & Geldanlage“ und legen Sie dann eine Umbuchung vom Girokonto auf das Sparkonto mit dieser Kategorie an. Die Kategorie ist ausgegeben, „Zu budgetieren“ bleibt gleich.';

  @override
  String get faqPersonalQ => 'Kann ich ein Konto für mich behalten?';

  @override
  String get faqPersonalA =>
      'Ja. Schalten Sie beim Anlegen des Kontos „Persönlich“ ein. Ihr Partner sieht dann nur Name und Saldo; die Buchungen bleiben auf Ihrem Telefon. Tun Sie das vor der ersten Synchronisierung: Ein bereits synchronisiertes Konto bleibt gemeinsam.';

  @override
  String get categoryNotFound =>
      'Diese Kategorie gibt es nicht mehr. Sie wurde vielleicht auf diesem oder dem Telefon Ihres Partners gelöscht.';

  @override
  String get budgetCurrencyLabel => 'Budgetwährung';

  @override
  String get budgetCurrencyHelper =>
      'Ihr Budget und alle Konten darin verwenden diese Währung. Konten außerhalb des Budgets können jede Währung haben.';

  @override
  String accountCurrencyLockedHelper(String currency) {
    return 'Konten im Budget verwenden die Budgetwährung ($currency). Schalten Sie „Im Budget berücksichtigen“ aus, um ein Konto in einer anderen Währung anzulegen.';
  }

  @override
  String get budgetBasicsSubtitle =>
      'So funktioniert das Umschlagprinzip in LedgerZero';

  @override
  String get factoryResetFailed =>
      'Das Zurücksetzen konnte nicht abgeschlossen werden. Starten Sie die App neu und versuchen Sie es erneut, oder löschen Sie den App-Speicher in den Android-Einstellungen.';

  @override
  String get startupFailedTitle => 'LedgerZero konnte nicht starten';

  @override
  String get startupFailedBody =>
      'Die Einstellungen der App konnten nicht gelesen werden. Versuchen Sie es erneut; hilft das nicht, starten Sie Ihr Telefon neu.';

  @override
  String get hiddenCategoriesGroup => 'Ausgeblendete Kategorien';

  @override
  String get budgetOverwriteTitle => 'Budgetierte Beträge ersetzen?';

  @override
  String get budgetOverwriteConfirm => 'Ersetzen';

  @override
  String budgetCopyConfirmation(String month, String previous) {
    return '$month hat bereits budgetierte Beträge. Beim Kopieren erhält jede im $previous budgetierte Kategorie diesen Betrag; alle anderen Kategorien behalten ihre Beträge. Sie können das rückgängig machen.';
  }

  @override
  String budgetApplyTemplateConfirmation(String month, String template) {
    return '$month hat bereits budgetierte Beträge. Beim Anwenden von „$template“ erhalten die Kategorien der Vorlage deren Beträge; alle anderen Kategorien behalten ihre Beträge. Sie können das rückgängig machen.';
  }

  @override
  String get applyTemplateDescription =>
      'Nur die Kategorien der Vorlage werden geändert; alle anderen Kategorien behalten ihre Beträge.';

  @override
  String budgetCopiedFrom(String previous) {
    return 'Aus $previous kopiert';
  }

  @override
  String budgetTemplateApplied(String template) {
    return '„$template“ angewendet';
  }

  @override
  String get budgetResetDone => 'Budget zurückgesetzt';

  @override
  String get budgetNothingChanged => 'Nichts zu ändern';

  @override
  String get budgetAmountNegative =>
      'Ein budgetierter Betrag kann nicht negativ sein.';

  @override
  String get txApproved => 'Bestätigt';

  @override
  String clearedInAccount(String account) {
    return 'Gebucht in $account';
  }

  @override
  String get txTransferCurrencyMismatch =>
      'Beide Konten einer Umbuchung müssen dieselbe Währung haben.';

  @override
  String netWorthPerCurrency(String currency) {
    return 'Konten in $currency';
  }

  @override
  String get scheduledAccountClosed =>
      'Konto geschlossen: Es wird nichts gebucht';

  @override
  String closeAccountSchedulesWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count geplante Transaktionen nutzen dieses Konto. Solange das Konto geschlossen ist, wird dafür nichts gebucht.',
      one:
          '1 geplante Transaktion nutzt dieses Konto. Solange das Konto geschlossen ist, wird dafür nichts gebucht.',
    );
    return '$_temp0';
  }

  @override
  String get scheduledEndBeforeNext =>
      'Das Enddatum darf nicht vor dem nächsten Datum liegen.';

  @override
  String rulesImportDroppedActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Aktionen verwiesen auf Kategorien, Empfänger oder Konten, die es hier nicht gibt, und wurden entfernt.',
      one:
          '1 Aktion verwies auf eine Kategorie, einen Empfänger oder ein Konto, das es hier nicht gibt, und wurde entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get ruleAmountValueLabel => 'Betrag (negativ = Ausgabe)';

  @override
  String cardNotificationsStatusFailed(String error) {
    return 'Nicht hinzugefügt: $error';
  }

  @override
  String get cardNotificationsStatusDuplicate =>
      'Nicht hinzugefügt: Eine Transaktion mit diesem Betrag gibt es schon';

  @override
  String get cardNotificationsAddAnyway => 'Trotzdem hinzufügen';

  @override
  String cardNotificationsProcessError(String error) {
    return 'Erfasste Benachrichtigungen konnten nicht verarbeitet werden: $error';
  }

  @override
  String get cardNotificationsLogDelete => 'Angezeigte Einträge löschen';

  @override
  String cardNotificationsLogDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die $count angezeigten Einträge aus dem Protokoll löschen? Benachrichtigungen, die auf Sie warten, bleiben erhalten.',
      one:
          'Den angezeigten Eintrag aus dem Protokoll löschen? Benachrichtigungen, die auf Sie warten, bleiben erhalten.',
    );
    return '$_temp0';
  }

  @override
  String cardNotificationsStorageReset(String date) {
    return 'Der Erfassungsspeicher wurde am $date zurückgesetzt, weil der Schlüsselspeicher dieses Telefons seinen Schlüssel nicht mehr hatte. Davor erfasste Benachrichtigungen sind verloren; prüfen Sie Ihre Bank-App auf Zahlungen von vor diesem Datum.';
  }

  @override
  String get cardNotificationsListenerDisconnected =>
      'Der Zugriff ist erteilt, aber Android hat den Benachrichtigungsdienst von LedgerZero nicht verbunden, daher wird nichts erfasst. Schalten Sie den Benachrichtigungszugriff in den Systemeinstellungen aus und wieder ein oder starten Sie das Telefon neu.';

  @override
  String get lockScreenOpenError =>
      'LedgerZero konnte seine Datenbankdatei gerade nicht öffnen. Ihre Daten sind nicht betroffen. Versuchen Sie es erneut; wenn es weiterhin fehlschlägt, starten Sie das Telefon neu.';

  @override
  String lockScreenAuthFailed(String reason) {
    return 'Entsperren hat nicht geklappt: $reason';
  }

  @override
  String get setupExistingDataKept =>
      'Ihre vorhandenen Daten auf diesem Telefon wurden gefunden und behalten.';

  @override
  String get csvBankFormat => 'Bankformat';

  @override
  String get csvBankFormatNone => 'Keines (Spalten nach Namen)';

  @override
  String csvBankFormatDetected(String name) {
    return 'An den Spaltenüberschriften erkannt: $name';
  }

  @override
  String csvHeaderLinesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen oberhalb der Spaltenüberschriften wurden übersprungen.',
      one: '1 Zeile oberhalb der Spaltenüberschriften wurde übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String csvDateFormatAmbiguous(String format, String other) {
    return 'Tag und Monat könnten vertauscht sein: Sowohl $format als auch $other passen zu allen Daten. Prüfen Sie die Daten in der Vorschau.';
  }

  @override
  String get csvIssueNoRows =>
      'Die Datei enthält unterhalb der Spaltenüberschriften keine Datenzeilen.';

  @override
  String csvIssueInvalidDatesSkipped(int count, String format) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen haben ein Datum, das nicht zum Format $format passt, und werden übersprungen.',
      one:
          '1 Zeile hat ein Datum, das nicht zum Format $format passt, und wird übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String csvIssueInvalidAmountsBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen haben unlesbare Beträge.',
      one: '1 Zeile hat einen unlesbaren Betrag.',
    );
    return '$_temp0 Prüfen Sie die Betragsspalte und das Dezimaltrennzeichen.';
  }

  @override
  String get csvMoreColumns => 'Weitere Spalten';

  @override
  String get csvFieldDebit => 'Soll-Spalte';

  @override
  String get csvFieldCredit => 'Haben-Spalte';

  @override
  String get csvFieldDebitCreditFlag => 'Soll/Haben-Kennzeichen (S/H)';

  @override
  String get csvFieldInflowPayee => 'Empfänger bei Eingängen';

  @override
  String get csvFieldTransfer => 'Umbuchung (anderes Konto)';

  @override
  String importAccountFromFile(String names) {
    return 'Konto aus der Datei ($names)';
  }

  @override
  String get possibleDuplicateWarning =>
      'Eine vorhandene Buchung ohne Empfänger (z. B. eine Umbuchung) hat dasselbe Datum und denselben Betrag.';

  @override
  String importPossibleDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen entsprechen nach Datum und Betrag vorhandenen Buchungen ohne Empfänger und sind abgewählt.',
      one:
          '1 Zeile entspricht nach Datum und Betrag einer vorhandenen Buchung ohne Empfänger und ist abgewählt.',
    );
    return '$_temp0';
  }

  @override
  String importTransferLegs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen sind Umbuchungen und werden mit ihren Gegenstücken verknüpft, wenn beide Konten importiert werden.',
      one:
          '1 Zeile ist eine Umbuchung und wird mit ihrem Gegenstück verknüpft, wenn beide Konten importiert werden.',
    );
    return '$_temp0';
  }

  @override
  String importRowsBeforeAccountStart(
    int count,
    String account,
    String date,
    String amount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen liegen vor dem Beginn von $account ($date). Der Anfangssaldo von $amount enthält sie bereits, sie würden also doppelt gezählt.',
      one:
          '1 Zeile liegt vor dem Beginn von $account ($date). Der Anfangssaldo von $amount enthält sie bereits, sie würde also doppelt gezählt.',
    );
    return '$_temp0';
  }

  @override
  String importAdjustStartingBalance(String amount) {
    return 'Anfangssaldo anpassen, damit diese Zeilen den heutigen Kontostand von $amount nicht verändern';
  }

  @override
  String get importAdjustStartingBalances =>
      'Anfangssalden anpassen, damit diese Zeilen die heutigen Kontostände nicht verändern';

  @override
  String importStartingBalanceChange(String account, String from, String to) {
    return '$account: Anfangssaldo $from → $to';
  }

  @override
  String get ynabImportDateFormat => 'Datumsformat in Register.csv';

  @override
  String get ynabImportDateFormatAmbiguous =>
      'Kein Tag über 12 in der Datei: Tag und Monat könnten vertauscht sein. Prüfen Sie ein Datum und wechseln Sie das Format bei Bedarf.';

  @override
  String get ynabImportTrackingSwitch =>
      'Tracking-Konto (außerhalb des Budgets)';

  @override
  String get ynabImportTrackingHint =>
      'Konten, deren Buchungen keine Kategorie haben, sind als Tracking-Konten voreingestellt (YNAB erlaubt Kategorien nur in Budgetkonten); ihr Geld bleibt außerhalb des Budgets.';

  @override
  String ynabImportMergedAccounts(String accounts) {
    return 'Bereits in LedgerZero vorhanden: $accounts. Die YNAB-Daten werden diesen Konten hinzugefügt; sie behalten ihre Einstellung als Budget- oder Tracking-Konto.';
  }

  @override
  String ynabImportMergedStartingBalance(String account, String amount) {
    return '$account: Der Anfangssaldo von $amount wird auf 0 gesetzt, weil die YNAB-Daten einen eigenen Anfangssaldo mitbringen. Sonst würde der Anfangssaldo doppelt gezählt.';
  }

  @override
  String get ynabImportMergedAccount =>
      'Vorhandenes Konto – die YNAB-Daten werden ihm hinzugefügt';

  @override
  String get ynabImportCategoriesCount => 'Kategorien';

  @override
  String get ynabImportCategoriesOnlyInBudget => 'Kategorien nur in Budget.csv';

  @override
  String ynabImportAlreadyImported(String date) {
    return 'Dieser Export wurde bereits am $date importiert. Ein erneuter Import verdoppelt seine Buchungen.';
  }

  @override
  String syncErrorClockSkew(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Die Uhr des anderen Telefons weicht um $minutes Minuten ab. Stellen Sie auf beiden Telefonen Datum und Uhrzeit auf automatisch und versuchen Sie es erneut.',
      one:
          'Die Uhr des anderen Telefons weicht um 1 Minute ab. Stellen Sie auf beiden Telefonen Datum und Uhrzeit auf automatisch und versuchen Sie es erneut.',
    );
    return '$_temp0';
  }

  @override
  String get syncClockNotice =>
      'Eine Änderungsdatei eines anderen Geräts enthält Zeiten, die mehr als 5 Minuten in der Zukunft liegen. Prüfen Sie, ob dessen Uhr auf automatische Zeit eingestellt ist; bis dahin gewinnen seine Änderungen jeden Konflikt.';

  @override
  String syncForeignFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien aus einem alten Sync-Ordner',
      one: '1 Datei aus einem alten Sync-Ordner',
    );
    return '$_temp0';
  }

  @override
  String get syncForeignFilesExplanation =>
      'Diese Dateien wurden geschrieben, bevor dieser Sync-Ordner eingerichtet wurde, und lassen sich mit seinem Schlüssel nicht lesen. Sie werden ignoriert. Entfernen Sie sie aus dem Ordner oder ignorieren Sie sie weiterhin.';

  @override
  String get syncForeignRemove => 'Entfernen';

  @override
  String get syncForeignIgnore => 'Ignorieren';

  @override
  String syncIndicatorConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Konflikte',
      one: '1 Konflikt',
    );
    return '$_temp0';
  }

  @override
  String syncIndicatorFailedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht übernommen werden',
      one: '1 Datei konnte nicht übernommen werden',
    );
    return '$_temp0';
  }

  @override
  String syncIndicatorForeignFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien aus einem alten Sync-Ordner',
      one: '1 Datei aus einem alten Sync-Ordner',
    );
    return '$_temp0';
  }

  @override
  String get syncIndicatorSeeSettings => 'Siehe Sync-Einstellungen';

  @override
  String get syncJoinExistingDataTitle =>
      'Daten dieses Telefons zusammenführen?';

  @override
  String syncJoinExistingDataMessage(int accounts, int transactions) {
    String _temp0 = intl.Intl.pluralLogic(
      accounts,
      locale: localeName,
      other: '$accounts Konten',
      one: '1 Konto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      transactions,
      locale: localeName,
      other: '$transactions Buchungen',
      one: '1 Buchung',
    );
    return 'Dieses Telefon hat bereits $_temp0 und $_temp1. Sie werden in das gemeinsame Budget übernommen. Ein Konto, das auf beiden Telefonen unter demselben Namen existiert, erscheint danach doppelt; löschen Sie eines davon oder benennen Sie es um.';
  }

  @override
  String get syncJoinExistingDataConfirm => 'Zusammenführen und beitreten';

  @override
  String get restoreMemberWarningTitle =>
      'Sicherung eines anderen Haushaltsmitglieds';

  @override
  String get restoreMemberWarningMessage =>
      'Buchungen persönlicher Konten gibt es nur in den Sicherungen des Telefons, zu dem sie gehören. Nach dieser Wiederherstellung gehören die persönlichen Konten aus der Sicherung Ihnen, und die persönlichen Konten, die jetzt Ihnen gehören, werden zu denen Ihres Partners: Ihre Buchungen sind dann nicht mehr auf diesem Telefon. Fahren Sie nur fort, wenn Sie genau das möchten.';

  @override
  String get restoreOldBackupWarningTitle => 'Alte Sicherung';

  @override
  String restoreOldBackupWarningMessage(int days) {
    return 'Diese Sicherung ist älter als $days Tage. Einträge, die seitdem auf einem anderen Telefon gelöscht wurden, können wieder auftauchen, weil die Synchronisierung sich an diese Löschungen nicht mehr erinnert.';
  }

  @override
  String get restoreAnywayAction => 'Trotzdem wiederherstellen';

  @override
  String get restoreSyncKeyNote =>
      'Eine Sicherung enthält auch den Sync-Schlüssel: Wer die Sicherungsdatei und ihr Passwort hat, kann den Sync-Ordner des Haushalts lesen.';

  @override
  String get backupPersonalNote =>
      'Buchungen persönlicher Konten sind nur in den Sicherungen dieses Telefons enthalten; sie werden nie auf das andere Telefon übertragen.';

  @override
  String get backupNudgeTitle => 'Jetzt sichern';

  @override
  String get backupNudgeMessage =>
      'Sie haben persönliche Konten, und die letzte Sicherung ist älter als 7 Tage (oder es gibt keine). Deren Buchungen werden nie mit dem anderen Telefon synchronisiert: Nur die Sicherungen dieses Telefons enthalten sie.';

  @override
  String get autoBackupTitle => 'Automatische Sicherungen';

  @override
  String autoBackupExplanation(int count) {
    return 'Einmal am Tag speichert die App eine verschlüsselte Sicherung auf diesem Telefon und behält die letzten $count. Sie verwendet das hier gewählte Sicherungspasswort, und eine solche Sicherung lässt sich wie jede andere wiederherstellen. Kopieren Sie den Ordner ab und zu auf einen Computer: Bei einem verlorenen oder zurückgesetzten Telefon sind auch diese Sicherungen weg.';
  }

  @override
  String get autoBackupSwitch => 'Automatisch sichern';

  @override
  String get autoBackupStatusOff => 'Aus';

  @override
  String get autoBackupStatusPending => 'Ein. Noch keine Sicherung.';

  @override
  String autoBackupStatusLast(String date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String autoBackupStatusFailed(String date, String error) {
    return 'Letzter Versuch fehlgeschlagen ($date): $error';
  }

  @override
  String autoBackupFolder(String path) {
    return 'Ordner: $path';
  }

  @override
  String get autoBackupNow => 'Jetzt sichern';

  @override
  String get autoBackupSaved => 'Sicherung gespeichert';

  @override
  String autoBackupFailed(String error) {
    return 'Die automatische Sicherung ist fehlgeschlagen: $error';
  }

  @override
  String get autoBackupChangePassword => 'Sicherungspasswort ändern';

  @override
  String get autoBackupPasswordTitle => 'Passwort für automatische Sicherungen';

  @override
  String get autoBackupPasswordExplanation =>
      'Automatische Sicherungen werden mit diesem Passwort verschlüsselt. Bewahren Sie es auf: Ohne das Passwort lassen sie sich nicht wiederherstellen.';

  @override
  String get autoBackupTurnOn => 'Einschalten';

  @override
  String get autoBackupPasswordChanged =>
      'Passwort geändert. Die nächste Sicherung verwendet es.';

  @override
  String get autoBackupRestore => 'Automatische Sicherung wiederherstellen';

  @override
  String get autoBackupRestoreTitle => 'Welche Sicherung?';

  @override
  String get autoBackupNone =>
      'Auf diesem Telefon gibt es keine automatischen Sicherungen.';

  @override
  String autoBackupFileSize(String size) {
    return '$size KB';
  }

  @override
  String get autoBackupDeleteAll => 'Automatische Sicherungen löschen';

  @override
  String autoBackupDeleteAllConfirm(int count) {
    return 'Alle $count automatischen Sicherungen auf diesem Telefon löschen?';
  }

  @override
  String get autoBackupDeleted => 'Automatische Sicherungen gelöscht';

  @override
  String autoFillWaitingTitle(String month) {
    return '$month wird gefüllt, sobald das Geld da ist';
  }

  @override
  String autoFillWaitingBody(String total, String missing) {
    return '$total stehen bereit; bei „Zu budgetieren“ fehlen noch $missing. Gefüllt wird von selbst, sobald das Geld eingegangen ist.';
  }

  @override
  String get autoFillAnyway => 'Trotzdem füllen';

  @override
  String splitRemaining(String amount) {
    return 'Verbleibend: $amount';
  }

  @override
  String splitOverBy(String amount) {
    return '$amount zu viel';
  }

  @override
  String reportNetWorthOtherCurrencies(
    String budgetCurrency,
    String currencies,
  ) {
    return 'Nur Konten in $budgetCurrency. Nicht enthalten: Konten in $currencies.';
  }

  @override
  String reportBudgetVsActualMonths(String months) {
    return 'Ganze Monate: $months';
  }

  @override
  String rulesAppliedSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Änderungen nicht vorgenommen: Abgeglichene Transaktionen bleiben in ihrem Konto, Transaktionen wechseln nicht in ein Konto mit anderer Währung und erhalten in Konten außerhalb des Budgets keine Kategorie.',
      one:
          '1 Änderung nicht vorgenommen: Abgeglichene Transaktionen bleiben in ihrem Konto, Transaktionen wechseln nicht in ein Konto mit anderer Währung und erhalten in Konten außerhalb des Budgets keine Kategorie.',
    );
    return '$_temp0';
  }

  @override
  String cardNotificationsDuplicatesHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zahlungen nicht hinzugefügt: Sie sehen aus wie vorhandene Transaktionen',
      one:
          '1 Zahlung nicht hinzugefügt: Sie sieht aus wie eine vorhandene Transaktion',
    );
    return '$_temp0';
  }

  @override
  String cardNotificationsDuplicatesBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zahlungen wurden nicht hinzugefügt, weil sie wie vorhandene Transaktionen aussehen. War eine davon ein eigener Kauf, tippen Sie dort auf „Trotzdem hinzufügen“.',
      one:
          '1 Zahlung wurde nicht hinzugefügt, weil sie wie eine vorhandene Transaktion aussieht. War es ein eigener Kauf, tippen Sie auf „Trotzdem hinzufügen“.',
    );
    return '$_temp0';
  }

  @override
  String get cardNotificationsHeldUnclear =>
      'Nennt einen Betrag, sagt aber nicht eindeutig, dass Sie bezahlt haben';

  @override
  String get cardNotificationsHeldSeveralAmounts =>
      'Nennt mehrere Beträge: Fügen Sie jede Zahlung selbst hinzu';

  @override
  String cardNotificationsHeldReplaces(String amount) {
    return 'Ist das der endgültige Betrag der zuvor vorgemerkten $amount? „Ersetzen“ ändert diese Transaktion, „Einzeln hinzufügen“ behält beide.';
  }

  @override
  String get cardNotificationsReplace => 'Ersetzen';

  @override
  String get cardNotificationsAddSeparately => 'Einzeln hinzufügen';

  @override
  String get cardNotificationsAuthorisationMemo =>
      'Vorgemerkter Betrag, der endgültige Betrag kann abweichen';

  @override
  String get cardNotificationsAttentionTitle =>
      'Kartenbenachrichtigungen brauchen einen Blick';

  @override
  String get cardNotificationsAttentionAccess =>
      'Der Benachrichtigungszugriff ist aus, es werden keine Zahlungen erfasst.';

  @override
  String get cardNotificationsAttentionListener =>
      'Android hat den Benachrichtigungsdienst nicht verbunden, es werden keine Zahlungen erfasst.';

  @override
  String cardNotificationsAttentionStorageReset(String date) {
    return 'Der Erfassungsspeicher wurde am $date zurückgesetzt; davor erfasste Benachrichtigungen sind verloren.';
  }

  @override
  String cardNotificationsAttentionWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfasste Benachrichtigungen warten auf Sie',
      one: '1 erfasste Benachrichtigung wartet auf Sie',
    );
    return '$_temp0';
  }

  @override
  String cardNotificationsAttentionFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zahlungen konnten nicht hinzugefügt werden',
      one: '1 Zahlung konnte nicht hinzugefügt werden',
    );
    return '$_temp0';
  }

  @override
  String cardNotificationsAttentionBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge brauchen Ihre Aufmerksamkeit',
      one: '1 Eintrag braucht Ihre Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get syncIndicatorUpdateApp =>
      'App aktualisieren: Ein anderes Gerät verwendet eine neuere Version';

  @override
  String get notificationSyncUpdateTitle =>
      'LedgerZero aktualisieren, um weiter zu synchronisieren';

  @override
  String get notificationSyncUpdateBody =>
      'Ein anderes Gerät verwendet eine neuere Version von LedgerZero. Dessen Änderungen kommen an, sobald Sie die App aktualisieren.';

  @override
  String get restoreSyncNoRollbackNote =>
      'Auf diesem Telefon ist die Synchronisierung eingerichtet: Eine Wiederherstellung macht bereits synchronisierte Änderungen nicht rückgängig, auch nicht die dieses Telefons. Sie kommen aus dem Sync-Ordner zurück. Eine Wiederherstellung bringt verlorene Daten zurück; sie setzt das gemeinsame Budget nicht auf einen früheren Stand zurück.';

  @override
  String get lanTurnOffConfirmTitle => 'WLAN-Synchronisierung ausschalten?';

  @override
  String get lanTurnOffConfirmMessage =>
      'Dieses Telefon synchronisiert nicht mehr und vergisst die Kopplung. Ihre Daten bleiben auf beiden Telefonen. Um wieder zu synchronisieren, müssen die Telefone mit einem neuen Code erneut gekoppelt werden.';

  @override
  String get syncProviderNoneConfirmTitle => 'Synchronisierung beenden?';

  @override
  String get syncProviderNoneConfirmMessage =>
      'Dieses Telefon tauscht keine Änderungen mehr mit Ihren anderen Geräten aus, bis Sie den Speicherdienst wieder auswählen. Änderungen aus der Zwischenzeit werden dann gesendet.';

  @override
  String get syncStopAction => 'Synchronisierung beenden';

  @override
  String csvIssueAllInflows(int count) {
    return 'Alle $count Beträge würden als Einnahmen importiert. Wenn dies eine Kartenabrechnung ist, die Ausgaben als positive Zahlen aufführt, schalten Sie „Negative Werte sind Ausgaben“ aus. Hat die Datei getrennte Spalten für Ausgänge und Eingänge, ordnen Sie beide unter „Weitere Spalten“ zu.';
  }

  @override
  String csvIssueVoidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen sind in der Datei als zurückgenommen, fehlgeschlagen oder abgelehnt markiert und werden ausgelassen.',
      one:
          '1 Zeile ist in der Datei als zurückgenommen, fehlgeschlagen oder abgelehnt markiert und wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get csvFieldFee => 'Gebühr';

  @override
  String importPossibleDuplicateOf(String payee, String date) {
    return 'Mögliches Duplikat: $payee am $date hat denselben Betrag. Setzen Sie den Haken, wenn dies eine eigene Buchung ist.';
  }

  @override
  String importPossibleDuplicateOfNoPayee(String date) {
    return 'Mögliches Duplikat: Eine Buchung ohne Empfänger am $date (z. B. eine Umbuchung) hat denselben Betrag. Setzen Sie den Haken, wenn dies eine eigene Buchung ist.';
  }

  @override
  String importPossibleDuplicatesNearby(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen haben denselben Betrag wie eine vorhandene Buchung des Kontos innerhalb von $days Tagen und sind abgewählt. Setzen Sie den Haken bei denen, die eigene Buchungen sind.',
      one:
          '1 Zeile hat denselben Betrag wie eine vorhandene Buchung des Kontos innerhalb von $days Tagen und ist abgewählt. Setzen Sie den Haken, wenn es eine eigene Buchung ist.',
    );
    return '$_temp0';
  }

  @override
  String importUnknownAccountsPartial(String names, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Diese Datei nennt Konten, die es hier nicht als offenes Konto gibt: $names. Es wird nichts importiert, bis Sie wählen: „Konto aus der Datei“ importiert die Zeilen der passenden Konten und lässt $count Zeilen aus; ein einzelnes Konto nimmt alle Zeilen auf.',
      one:
          'Diese Datei nennt Konten, die es hier nicht als offenes Konto gibt: $names. Es wird nichts importiert, bis Sie wählen: „Konto aus der Datei“ importiert die Zeilen der passenden Konten und lässt 1 Zeile aus; ein einzelnes Konto nimmt alle Zeilen auf.',
    );
    return '$_temp0';
  }

  @override
  String importUnknownAccountsNone(String names) {
    return 'Diese Datei nennt Konten, die es hier nicht als offenes Konto gibt: $names. Wählen Sie das Konto, in das alle Zeilen importiert werden.';
  }

  @override
  String importRowAccountNotFound(String name) {
    return 'Konto „$name“ nicht gefunden – wird nicht importiert';
  }

  @override
  String get importRowNoAccount =>
      'Kein Konto in der Datei – wird nicht importiert';

  @override
  String get importRowsWithoutAccount => 'Zeilen ohne Kontonamen';

  @override
  String get csvFieldApproved => 'Bestätigt';

  @override
  String get csvExportFormatTitle => 'CSV-Format';

  @override
  String get csvExportFormatStandard => 'Standard (durch Kommas getrennt)';

  @override
  String get csvExportFormatStandardHint =>
      'Für andere Apps und Skripte. Lässt sich wieder importieren.';

  @override
  String get csvExportFormatSpreadsheet =>
      'Für Excel (Semikolon, Dezimalkomma)';

  @override
  String get csvExportFormatSpreadsheetHint =>
      'Öffnet sich in einem deutschen Excel mit richtigen Spalten und Umlauten. Lässt sich ebenfalls wieder importieren.';

  @override
  String get csvNoHeaderRow => 'Datei hat keine Kopfzeile';

  @override
  String get csvNoHeaderRowHint =>
      'Die erste Zeile wird als Buchung importiert. Die Spalten heißen #1, #2, …; prüfen Sie die Zuordnung anhand der Vorschau.';

  @override
  String get csvCustomDateFormat => 'Anderes Datumsformat …';

  @override
  String get csvCustomDateFormatHelp =>
      'd Tag, M Monat, y Jahr, H Stunde, m Minute, s Sekunde. Beispiele: d.M.yyyy oder MMM d, yyyy';

  @override
  String get csvCustomDateFormatInvalid =>
      'Dieses Muster kann nicht verwendet werden. Es braucht Tag (d), Monat (M) und Jahr (y), getrennt durch Satzzeichen oder Leerzeichen.';

  @override
  String ynabImportErrorInvalidAmount(String value) {
    return 'Der Betrag „$value“ im Export konnte nicht gelesen werden. Es wurde nichts importiert. Bitte exportieren Sie erneut aus YNAB, ohne die Dateien zu bearbeiten.';
  }

  @override
  String ynabImportErrorMissingBudgetColumns(String columns) {
    return 'In der Budget-Datei fehlen erforderliche Spalten: $columns. Es wurde nichts importiert. Wählen Sie die Budget- (oder Plan-)Datei eines unveränderten YNAB-Exports.';
  }

  @override
  String get ynabImportZipTile => 'YNAB-Export (ZIP-Datei)';

  @override
  String get ynabImportZipHint =>
      'Wählen Sie das ZIP, das YNAB herunterlädt; beide Dateien werden daraus übernommen.';

  @override
  String get ynabImportErrorInvalidZip =>
      'Diese ZIP-Datei enthält nicht die CSV-Dateien Register und Budget (oder Plan) eines YNAB-Exports.';

  @override
  String get ynabImportYnab4Zip => 'Gezippter Budget-Ordner (.zip)';

  @override
  String get ynabImportYnab4ZipHint =>
      'Lässt sich der Ordner auf diesem Telefon nicht lesen, packen Sie den .ynab4-Ordner am Computer als ZIP und wählen Sie die ZIP-Datei hier aus.';

  @override
  String get ynabImportErrorInvalidYnab4Zip =>
      'Diese ZIP-Datei enthält kein YNAB-4-Budget. Packen Sie den ganzen Ordner mit der Endung .ynab4.';

  @override
  String get importUndoLast => 'Letzten Import rückgängig machen';

  @override
  String importUndoLastInfo(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Letzter CSV-Import: $count Transaktionen am $date.',
      one: 'Letzter CSV-Import: 1 Transaktion am $date.',
    );
    return '$_temp0';
  }

  @override
  String importUndoConfirm(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die $count Transaktionen löschen, die der Import vom $date angelegt hat? Vom Import angelegte Empfänger bleiben erhalten.',
      one:
          'Die 1 Transaktion löschen, die der Import vom $date angelegt hat? Vom Import angelegte Empfänger bleiben erhalten.',
    );
    return '$_temp0';
  }

  @override
  String importUndoKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Transaktionen dieses Imports wurden seither bearbeitet, abgeglichen oder aufgeteilt und bleiben erhalten.',
      one:
          '1 Transaktion dieses Imports wurde seither bearbeitet, abgeglichen oder aufgeteilt und bleibt erhalten.',
    );
    return '$_temp0';
  }

  @override
  String get importUndoNothing =>
      'Alle Transaktionen des letzten Imports wurden seither geändert oder gelöscht. Es gibt nichts rückgängig zu machen.';

  @override
  String importUndoDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import rückgängig gemacht: $count Transaktionen gelöscht',
      one: 'Import rückgängig gemacht: 1 Transaktion gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get importUndoAction => 'Import rückgängig machen';

  @override
  String get importUndoFailed =>
      'Der Import konnte nicht rückgängig gemacht werden. Es wurde nichts geändert.';

  @override
  String get helpCsvStepsV2 =>
      'Zeilen oberhalb der Spaltennamen (Kontodaten) werden übersprungen, und eine Datei ohne Spaltennamen wird erkannt: Prüfen Sie die Zuordnung anhand der Vorschau.\nBeträge können in einer Spalte mit Vorzeichen oder in getrennten Soll- und Haben-Spalten stehen. Erscheinen Ausgaben als Einnahmen, schalten Sie „Negative Werte sind Ausgaben“ aus.\nIm Prüfschritt sind Zeilen abgewählt, die wie vorhandene Buchungen aussehen: Setzen Sie den Haken bei eigenen Buchungen und entfernen Sie ihn bei Zeilen, die Sie nicht möchten.\nIns falsche Konto importiert? „Letzten Import rückgängig machen“ auf diesem Bildschirm nimmt den Import zurück.';

  @override
  String supportEmailCopied(String email) {
    return 'Es wurde keine E-Mail-App gefunden. Die Adresse $email wurde in die Zwischenablage kopiert.';
  }

  @override
  String get linkCopied =>
      'Die Seite konnte nicht geöffnet werden. Die Adresse wurde in die Zwischenablage kopiert.';

  @override
  String get aboutTitle => 'Info';

  @override
  String aboutApp(String appName) {
    return 'Über $appName';
  }

  @override
  String get aboutSubtitle => 'Version, Lizenzen, Kontakt';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version (Build $build)';
  }

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get aboutLicensesSubtitle =>
      'Software und Schriften, mit denen diese App gebaut ist';

  @override
  String get aboutPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get aboutImprint => 'Impressum';

  @override
  String get budgetTemplateDeleteTitle => 'Vorlage löschen?';

  @override
  String budgetTemplateDeleteBody(String name) {
    return 'Die Vorlage „$name“ wird endgültig gelöscht. Monate, die bereits damit budgetiert wurden, behalten ihre Beträge.';
  }

  @override
  String get budgetTemplateDeleteAutoFill =>
      'Neue Monate werden automatisch aus dieser Vorlage gefüllt. Nach dem Löschen werden sie wie der Vormonat gefüllt.';

  @override
  String budgetTemplateDeleted(String name) {
    return 'Vorlage „$name“ gelöscht';
  }

  @override
  String get moveMoneyFailed =>
      'Das Geld konnte nicht verschoben werden. Es wurde nichts geändert.';

  @override
  String get factoryResetBackupOffer =>
      'Erstellen Sie zuerst eine Sicherung, falls Sie diese Daten noch einmal brauchen könnten.';

  @override
  String get factoryResetBackUpFirst => 'Zuerst sichern';

  @override
  String factoryResetTypeToConfirm(String word) {
    return 'Alle Daten auf diesem Telefon werden gelöscht, und die Einrichtung beginnt von vorn. Dies kann nicht rückgängig gemacht werden. Geben Sie zur Bestätigung $word ein.';
  }

  @override
  String get languagePhone => 'Sprache des Telefons';

  @override
  String languagePhoneCurrent(String language) {
    return 'Sprache des Telefons ($language)';
  }

  @override
  String dateFormatFollowLanguage(String pattern) {
    return 'Wie Sprache ($pattern)';
  }

  @override
  String get txInflowCategoryHint =>
      'Einnahmen fließen in „Zu budgetieren“. Wählen Sie nur für eine Erstattung eine Kategorie: Der Betrag fließt dann in diese Kategorie zurück.';

  @override
  String get txInflowToBeBudgetedSubtitle =>
      'Einnahmen, die Sie im Budget auf Kategorien verteilen';

  @override
  String get transactionNotFound =>
      'Diese Transaktion gibt es nicht mehr. Sie wurde vielleicht auf diesem oder dem Telefon Ihres Partners gelöscht, oder sie ist in der wiederhergestellten Sicherung nicht enthalten.';

  @override
  String get txSwipeApprove => 'Bestätigen';

  @override
  String txSortedBy(String field, String direction) {
    return 'Sortiert nach $field, $direction';
  }

  @override
  String get sortAscending => 'aufsteigend';

  @override
  String get sortDescending => 'absteigend';

  @override
  String get txSelectAllLoaded => 'Alle geladenen auswählen';

  @override
  String txSelectedLoadedOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die $count geladenen Transaktionen sind ausgewählt. Scrollen Sie nach unten, um weitere zu laden.',
      one:
          '1 geladene Transaktion ausgewählt. Scrollen Sie nach unten, um weitere zu laden.',
    );
    return '$_temp0';
  }

  @override
  String get txAccountClosed =>
      'Dieses Konto ist geschlossen und nimmt keine neuen Transaktionen an. Wählen Sie ein anderes Konto oder öffnen Sie es wieder.';

  @override
  String quickAddCurrencyNotConverted(String currency) {
    return 'Dieses Konto wird in $currency geführt: Der Betrag wird in $currency gebucht, nicht umgerechnet.';
  }

  @override
  String get ruleConditionUnevaluable =>
      'Trifft nie zu: Dieses Feld lässt sich so nicht vergleichen. Löschen Sie die Bedingung und fügen Sie sie neu hinzu.';

  @override
  String get ruleSaveUnevaluableCondition =>
      'Löschen Sie zuerst die mit „Trifft nie zu“ markierten Bedingungen.';

  @override
  String get ruleListUnevaluable =>
      'Trifft nie zu: Eine Bedingung vergleicht ein Feld auf eine nicht unterstützte Weise. Tippen Sie zum Korrigieren.';

  @override
  String get payeeNameTakenTitle => 'Name bereits vergeben';

  @override
  String payeeNameTakenMessage(String name) {
    return 'Es gibt bereits einen Empfänger „$name“. Möchten Sie diesen Empfänger mit ihm zusammenführen? Seine Transaktionen, Planungen und Regeln verwenden dann „$name“.';
  }

  @override
  String get scheduledFinishedPickNextDate =>
      'Beendet: Es wird nichts mehr gebucht. Wählen Sie ein nächstes Datum, um sie wieder zu starten.';

  @override
  String txApprovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen bestätigt',
      one: 'Transaktion bestätigt',
    );
    return '$_temp0';
  }

  @override
  String txCategorizedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kategorie für $count Transaktionen gesetzt',
      one: 'Kategorie gesetzt',
    );
    return '$_temp0';
  }

  @override
  String get restoreOlderVersion =>
      'Diese Sicherung stammt aus einer frühen Testversion von LedgerZero und kann mit dieser Version nicht wiederhergestellt werden.';

  @override
  String get lockScreenDatabaseDamaged =>
      'LedgerZero kann die Daten auf diesem Telefon nicht lesen: Die Datenbankdatei ist beschädigt. Setzen Sie die App zurück und stellen Sie dann eine Sicherung wieder her oder synchronisieren Sie erneut von Ihrem anderen Telefon. Automatische Sicherungen auf diesem Telefon bleiben beim Zurücksetzen erhalten.';

  @override
  String get lockScreenDatabaseTooOld =>
      'Die Daten auf diesem Telefon wurden von einer frühen Testversion von LedgerZero gespeichert, die diese Version nicht mehr öffnet. Setzen Sie die App zurück und richten Sie sie neu ein. Automatische Sicherungen auf diesem Telefon bleiben beim Zurücksetzen erhalten.';

  @override
  String get securityDataLocationTitle => 'Wo Ihre Daten liegen';

  @override
  String get securityDataLocationBody =>
      'Auf diesem Telefon, im privaten App-Speicher von LedgerZero, geschützt durch Android und Ihre Displaysperre. Ist die Android-Sicherung eingeschaltet, zusätzlich als Ende-zu-Ende-verschlüsselte Kopie in Ihrem Google-Konto, die nur die Displaysperre dieses Telefons öffnet. Sicherungs- und Sync-Dateien werden mit Ihrem Passwort bzw. Ihrer Passphrase verschlüsselt.';

  @override
  String get autoBackupPasswordMissing =>
      'Das Sicherungspasswort ist auf diesem Telefon nicht mehr gespeichert (zum Beispiel nach dem Umzug auf ein neues Telefon). Schalten Sie die automatischen Sicherungen aus und wieder ein, um es einzugeben.';

  @override
  String get dataLossWarning =>
      'Geht dieses Telefon verloren oder wird es zurückgesetzt, ist Ihr Budget weg, außer die Android-Sicherung ist eingeschaltet, eine Sicherungsdatei liegt an einem anderen Ort oder ein zweites Telefon synchronisiert mit diesem.';

  @override
  String get backupSaveTo => 'Speichern unter…';

  @override
  String get backupShare => 'Teilen…';

  @override
  String get backupSaved => 'Sicherung gespeichert';

  @override
  String get backupSaveToExplanation =>
      'Mit „Speichern unter…“ wählen Sie, wohin die Datei kommt: in einen Ordner auf dem Telefon, auf einen USB-Stick oder in eine Cloud-App wie Google Drive oder Dropbox. LedgerZero meldet sich nirgends an; das Hochladen übernimmt die gewählte App.';

  @override
  String get androidBackupTitle => 'Android-Sicherung';

  @override
  String get androidBackupExplanation =>
      'Ist die Android-Sicherung eingeschaltet (bei den meisten Telefonen unter Einstellungen > System > Sicherung), kopiert Android das Budget etwa einmal am Tag in Ihr Google-Konto, Ende-zu-Ende-verschlüsselt mit der Displaysperre dieses Telefons, und stellt es auf einem neuen Telefon wieder her. LedgerZero kann nicht prüfen, ob sie eingeschaltet ist, und ohne Displaysperre sichert Android nichts davon.';

  @override
  String androidBackupTooLarge(String size) {
    return 'Das Budget belegt $size MB. Android sichert höchstens 25 MB pro App und hört darüber ohne Meldung auf: Speichern Sie weiterhin Sicherungsdateien an einem anderen Ort.';
  }

  @override
  String budgetCurrencyFixedSubtitle(String currency) {
    return '$currency, die Währung der Konten in Ihrem Budget';
  }

  @override
  String budgetCurrencyFixedBody(String currency) {
    return 'Ihr Budget ist in $currency: Jedes Konto darin verwendet diese Währung, und „Zu budgetieren“ zählt sie zusammen. Konten außerhalb des Budgets können jede Währung haben.';
  }

  @override
  String get budgetCurrencyChangeAction => 'Budgetwährung ändern';

  @override
  String budgetCurrencyChangeConfirmTitle(String currency) {
    return 'Budgetwährung auf $currency ändern?';
  }

  @override
  String budgetCurrencyChangeConfirmBody(String from, String to) {
    return 'Die Konten in Ihrem Budget werden von $from auf $to umgestellt. Beträge werden NICHT umgerechnet: Aus 100 $from werden 100 $to.\n\nDas ist für eine Währung gedacht, die bei der Einrichtung versehentlich gewählt wurde. Um wirklich in eine andere Währung zu wechseln, schließen Sie diese Konten und eröffnen Sie neue in $to.\n\nKonten außerhalb des Budgets behalten ihre Währung. Die Änderung erreicht das andere Telefon mit der nächsten Synchronisierung.';
  }

  @override
  String budgetCurrencyChangeConfirmAction(String currency) {
    return 'Auf $currency ändern';
  }

  @override
  String budgetCurrencyChanged(String currency) {
    return 'Die Budgetwährung ist jetzt $currency';
  }

  @override
  String budgetCurrencyMixedWarning(
    String currencies,
    String currency,
    String accounts,
  ) {
    return 'Die Konten in Ihrem Budget verwenden verschiedene Währungen ($currencies). Beträge werden nie umgerechnet, daher zählt „Zu budgetieren“ verschiedene Währungen zusammen. Die Budgetwährung ist $currency; in einer anderen Währung: $accounts.';
  }

  @override
  String get budgetCurrencyMixedLeave => 'Aus dem Budget nehmen';

  @override
  String get budgetCurrencyMixedPickAccount =>
      'Welches Konto verlässt das Budget?';

  @override
  String get accountCurrencyJoinTitle => 'Nicht in der Budgetwährung';

  @override
  String accountCurrencyJoinBody(String account, String budget) {
    return 'Dieses Konto ist in $account, Ihr Budget in $budget. Beträge werden nie umgerechnet, daher kann ein Konto in einer anderen Währung nicht im Budget sein.\n\nWurde $account versehentlich gewählt, stellen Sie das Konto auf $budget um (Beträge werden NICHT umgerechnet: Aus 100 $account werden 100 $budget). Andernfalls lassen Sie es außerhalb des Budgets.';
  }

  @override
  String ynabImportCurrencyFixed(String currency) {
    return 'Konten in Ihrem Budget verwenden die Budgetwährung ($currency), daher auch die importierten Konten.';
  }

  @override
  String get seedGroupCardPayments => 'Kreditkartenzahlungen';

  @override
  String get txPaymentCategory =>
      'Eine Kreditkartenzahlungs-Kategorie kann nicht für eine Buchung verwendet werden. Wählen Sie die Kategorie, für die das Geld ausgegeben wurde; die Zahlungskategorie füllt sich selbst.';

  @override
  String cardPaymentMissing(String amount) {
    return 'Noch offen: $amount';
  }

  @override
  String get cardPaymentCovered => 'Kartensaldo gedeckt';

  @override
  String get cardPaymentCoverBalance => 'Kartensaldo decken';

  @override
  String get cardPaymentNothingMissing => 'Für diese Karte fehlt nichts.';

  @override
  String get budgetCreditOverspent =>
      'Kreditüberziehung: Kartenausgaben, die diese Kategorie nicht decken konnte. Sie werden zu Kartenschulden und nicht vom „Zu budgetieren“ des nächsten Monats abgezogen.';

  @override
  String get helpCardPaymentsTitle => 'Kreditkartenzahlungen';

  @override
  String get helpCardPaymentsBody =>
      'Jede Kreditkarte im Budget hat eine Zahlungskategorie mit ihrem Namen. Zahlen Sie mit der Karte, wandert das in der Ausgabenkategorie budgetierte Geld hierher und liegt bereit, wenn die Abrechnung kommt. Bezahlen Sie die Karte vom Girokonto, wird es wieder entnommen. Was die Kategorie nicht decken konnte, erscheint orange (Kreditüberziehung) und bleibt als Kartenschuld: Die Zahlungszeile zeigt es als noch offen.';

  @override
  String get helpCardPaymentsSteps =>
      'Zahlen Sie wie gewohnt mit der Karte, mit der Kategorie der Ausgabe.\nBezahlen Sie die Karte mit einer Umbuchung vom Girokonto auf die Karte.\nBestehende Schulden oder orange Kategorien: Weisen Sie den offenen Betrag der Zahlungskategorie zu (lange drücken, Kartensaldo decken).';

  @override
  String get guideCreditCardsBody =>
      'Kreditkarten: Eine Ausgabe mit der Karte verschiebt das Geld aus ihrer Kategorie in die Zahlungskategorie der Karte in der Gruppe Kreditkartenzahlungen. Reichte die Kategorie nicht, wird sie orange statt rot: Dieser Teil ist Kartenschuld und wird nicht vom „Zu budgetieren“ des nächsten Monats abgezogen. Weisen Sie der Zahlungskategorie Geld zu, um sie abzuzahlen.';

  @override
  String get accountCardPaymentTitle => 'Zahlungskategorie';

  @override
  String accountCardPaymentAvailable(String amount) {
    return 'Zur Zahlung der Karte zurückgelegt: $amount';
  }

  @override
  String categoryPaymentLocked(String card) {
    return 'Dies ist die Zahlungskategorie der Karte $card. Sie trägt den Namen der Karte, bleibt in Kreditkartenzahlungen und kann nicht gelöscht werden, solange die Karte offen und im Budget ist.';
  }

  @override
  String get tbbStatusReady => 'Bereit zum Zuweisen';

  @override
  String get tbbStatusOverassigned => 'Zu viel zugewiesen';

  @override
  String get tbbStatusAllAssigned => 'Alles zugewiesen';

  @override
  String get budgetViewProgress => 'Fortschrittsbalken anzeigen';

  @override
  String get accountsGroupOnBudget => 'Im Budget';

  @override
  String get accountsGroupOffBudget => 'Außerhalb des Budgets';

  @override
  String get accountsGroupClosed => 'Geschlossen';

  @override
  String get proTitle => 'LedgerZero Pro';

  @override
  String get proTagline => 'Einmal zahlen. Kein Abo.';

  @override
  String proFeatureIsPro(String feature) {
    return '$feature gehört zu LedgerZero Pro.';
  }

  @override
  String get proFeatureWifiSync => 'WLAN-Synchronisierung';

  @override
  String get proFeatureWifiSyncDescription =>
      'Teilen Sie ein Budget zwischen den Handys Ihres Haushalts. Jedes Handy, das synchronisiert, braucht Pro.';

  @override
  String get proFeatureCardCapture => 'Kartenbenachrichtigungen';

  @override
  String get proFeatureCardCaptureDescription =>
      'Kartenzahlungen automatisch aus den Benachrichtigungen Ihrer Bank buchen.';

  @override
  String get proFeaturePdfReports => 'PDF-Berichte';

  @override
  String get proFeaturePdfReportsDescription =>
      'Berichte als PDF exportieren, zum Drucken oder Teilen.';

  @override
  String get proFeatureBudgetTemplates => 'Budgetvorlagen';

  @override
  String get proFeatureBudgetTemplatesDescription =>
      'Einen Monat als Vorlage speichern, später anwenden und neue Monate automatisch füllen.';

  @override
  String get proFeatureRules => 'Regeln';

  @override
  String get proFeatureRulesDescription =>
      'Buchungen automatisch kategorisieren und umbenennen.';

  @override
  String get proAlwaysFree =>
      'Immer kostenlos: Budgetieren mit beliebig vielen Konten und Buchungen, Kreditkarten, CSV- und YNAB-Import, Export, Sicherungen und die App-Sperre.';

  @override
  String proBuy(String price) {
    return 'Pro für $price freischalten';
  }

  @override
  String get proBuyNoPrice => 'Pro freischalten';

  @override
  String get proRestore => 'Kauf wiederherstellen';

  @override
  String get proUnlocked => 'Pro ist freigeschaltet. Vielen Dank!';

  @override
  String get proContinue => 'Weiter';

  @override
  String get proPending =>
      'Zahlung ausstehend. Pro wird freigeschaltet, sobald Google Play die Zahlung bestätigt.';

  @override
  String get proStoreUnavailable =>
      'Google Play ist nicht verfügbar. Prüfen Sie, ob der Play Store installiert ist und Sie angemeldet sind, und versuchen Sie es erneut.';

  @override
  String get proRestored =>
      'Ihr Kauf wurde wiederhergestellt. Pro ist freigeschaltet.';

  @override
  String get proNothingToRestore =>
      'Für das im Play Store angemeldete Google-Konto wurde kein Kauf gefunden.';

  @override
  String get proPurchaseFailed =>
      'Der Kauf ist nicht zustande gekommen. Bitte versuchen Sie es erneut.';

  @override
  String get proSettingsSubtitle =>
      'Synchronisierung, Kartenbenachrichtigungen und mehr. Einmal zahlen.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proBadgeSemantics => 'Benötigt LedgerZero Pro';

  @override
  String get proDevelopmentUnlock => 'Pro freigeschaltet (Entwicklungsversion)';

  @override
  String get legalTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get legalLoadFailed => 'Diese Seite konnte nicht geladen werden.';

  @override
  String get rateApp => 'LedgerZero bewerten';

  @override
  String get rateAppSubtitle =>
      'Sagen Sie anderen auf Google Play, was Sie denken';

  @override
  String get rateAppFailed => 'Google Play konnte nicht geöffnet werden.';

  @override
  String get proNeedsGuardian =>
      'Ein Elternteil oder Erziehungsberechtigter hat Käufe für dieses Konto nicht genehmigt.';
}
