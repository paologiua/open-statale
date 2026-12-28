import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/design_system/components/band_header.dart';
import 'package:open_statale/design_system/components/choice_sheet.dart';
import 'package:open_statale/design_system/components/sheet_card.dart';
import 'package:open_statale/design_system/components/stub_card.dart';
import 'package:open_statale/design_system/components/ticket_card.dart';
import 'package:open_statale/design_system/components/value_tile.dart';
import 'package:open_statale/design_system/icons/app_icons.dart';
import 'package:open_statale/design_system/primitives/app_outline.dart';
import 'package:open_statale/design_system/theme/app_theme.dart';
import 'package:open_statale/features/shared/grade_tile.dart';
import 'package:open_statale/features/shared/path_step.dart';

import 'scene.dart';
import 'data.dart';

void none() {}
Widget host(S s, Widget child) => ProviderScope(
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.materialLight,
    darkTheme: AppTheme.materialDark,
    localizationsDelegates: FLocalizations.localizationsDelegates,
    supportedLocales: FLocalizations.supportedLocales,
    locale: const Locale('it'),
    home: child,
    builder: (_, c) =>
        FTheme(data: s.dark ? AppTheme.forDark : AppTheme.forLight, child: c!),
  ),
);

class V {
  const V(this.name, this.child);
  final String name;
  final Widget Function(BuildContext c) child;
}

final _key = GlobalKey();

void board(String id, String title, String use, List<V> vs) =>
    scene('comp-$id', (s) async {
      await s.open(
        CanvasSource(),
        settle: false,
        raw: host(
          s,
          Builder(
            builder: (c) => ColoredBox(
              color: c.colors.background,
              child: SingleChildScrollView(
                child: Padding(
                  key: _key,
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.headline(title),
                      const SizedBox(height: 8),
                      AppText(
                        use,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                      for (final v in vs) ...[
                        const SizedBox(height: 24),
                        AppText.caption(v.name, tone: AppTextTone.muted),
                        const SizedBox(height: 8),
                        v.child(c),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await s.pumpAll(15);
      s.setSize(Size(390, s.t.getSize(find.byKey(_key)).height.ceilToDouble()));
      await s.pumpAll(6);
      await s.shot('Comp$id', isTall: false);
    });

void overlay(String id, void Function(BuildContext c) show) =>
    scene('comp-$id', (s) async {
      late BuildContext ctx;
      await s.open(
        CanvasSource(),
        settle: false,
        raw: host(
          s,
          Builder(
            builder: (c) {
              ctx = c;
              return ColoredBox(
                color: c.colors.background,
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      );
      await s.pumpAll(3);
      show(ctx);
      await s.pumpAll(15);
      await s.shot('Comp$id', isTall: false);
    });

Widget wrap(List<Widget> c) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: c,
);
List<AppTint> tints(BuildContext c) => [
  c.colors.violet,
  c.colors.sun,
  c.colors.mint,
  c.colors.peach,
  c.colors.sky,
];

void main() {
  board(
    'Pulsanti',
    'Pulsanti',
    'AppButton. Uno solo pieno per pagina; gli altri con bordo o senza sfondo.',
    [
      V('Principale', (_) => const AppButton(label: 'Prenota', onPress: none)),
      V(
        'Secondario',
        (_) => const AppButton(
          label: 'Riprova',
          variant: AppButtonVariant.secondary,
          onPress: none,
        ),
      ),
      V(
        'Con bordo e icona',
        (_) => const AppButton(
          label: 'Apri il PDF',
          icon: AppIcons.pdf,
          variant: AppButtonVariant.outline,
          onPress: none,
        ),
      ),
      V(
        'Senza sfondo',
        (_) => const AppButton(
          label: 'Annulla',
          variant: AppButtonVariant.ghost,
          onPress: none,
        ),
      ),
      V(
        'Distruttivo',
        (_) => const AppButton(
          label: 'Annulla prenotazione',
          variant: AppButtonVariant.destructive,
          onPress: none,
        ),
      ),
      V(
        'In attesa',
        (_) => const AppButton(label: 'Accedi', loading: true, onPress: none),
      ),
      V('Disattivato', (_) => const AppButton(label: 'Accedi', onPress: null)),
      V(
        'Misure: sm, md, lg',
        (_) => wrap(const [
          AppButton(
            label: 'Piccolo',
            size: AppButtonSize.sm,
            expand: false,
            onPress: none,
          ),
          AppButton(
            label: 'Medio',
            size: AppButtonSize.md,
            expand: false,
            onPress: none,
          ),
          AppButton(label: 'Grande', expand: false, onPress: none),
        ]),
      ),
      V(
        'Solo icona',
        (c) => wrap([
          const AppInlineIconButton(
            icon: AppIcons.favorite,
            semanticLabel: 'Aggiungi ai preferiti',
            onPress: none,
          ),
          const AppInlineIconButton(
            icon: AppIcons.remove,
            semanticLabel: 'Togli',
            onPress: none,
          ),
          const AppInlineIconButton(
            icon: AppIcons.chevronRight,
            semanticLabel: 'Avanti',
            onPress: none,
          ),
        ]),
      ),
    ],
  );
  board(
    'Campi',
    'Campi e interruttori',
    'AppTextField, AppSearchField, AppSwitch. L’etichetta si vede sempre, l’errore sta sotto il campo.',
    [
      V(
        'Vuoto',
        (_) => const AppTextField(label: 'Email', hint: 'nome.cognome'),
      ),
      V(
        'Compilato',
        (_) => AppTextField(
          label: 'Email',
          controller: TextEditingController(text: 'marta.rinaldi'),
        ),
      ),
      V(
        'Password',
        (_) => AppTextField.password(
          label: 'Password',
          controller: TextEditingController(text: 'canvas-only'),
        ),
      ),
      V(
        'Disattivato',
        (_) => AppTextField(
          label: 'Email',
          enabled: false,
          controller: TextEditingController(text: 'marta.rinaldi'),
        ),
      ),
      V(
        'Ricerca',
        (_) => AppSearchField(
          label: 'Aggiungi un corso',
          hint: 'Nome, docente o codice',
          onChange: (_) {},
        ),
      ),
      V(
        'Interruttore acceso e spento',
        (_) => wrap([
          AppSwitch(value: true, semanticLabel: 'Acceso', onChange: (_) {}),
          AppSwitch(value: false, semanticLabel: 'Spento', onChange: (_) {}),
        ]),
      ),
    ],
  );
  board(
    'Etichette',
    'Etichette e riquadri',
    'AppBadge, ValueTile, GradeTile, AppIcon, AppDuotoneTile, AppOutline. Sun vuol dire «da fare», mint «fatto».',
    [
      V(
        'Etichetta nelle cinque tinte',
        (c) => wrap([
          const AppBadge(label: '9 CFU'),
          for (final (i, l) in [
            'Voto',
            'Da fare',
            'Fatto',
            'Scritto',
            'Orale',
          ].indexed)
            AppBadge(label: l, tint: tints(c)[i]),
        ]),
      ),
      V(
        'Riquadro con valore',
        (c) => wrap([
          for (final (i, l) in ['28', '30L', 'ID', '24', '18'].indexed)
            ValueTile(l, tint: tints(c)[i]),
        ]),
      ),
      V(
        'Riquadro con icona',
        (c) => wrap([
          for (final (i, l) in [
            AppIcons.exam,
            AppIcons.fees,
            AppIcons.check,
            AppIcons.notice,
            AppIcons.seat,
          ].indexed)
            ValueTile.icon(l, tint: tints(c)[i]),
        ]),
      ),
      V(
        'Icona su tinta',
        (c) => wrap([
          for (final (i, l) in [
            AppIcons.selfCertification,
            AppIcons.certificate,
            AppIcons.grants,
            AppIcons.time,
            AppIcons.healthCare,
          ].indexed)
            AppIcon.tinted(l, tint: tints(c)[i]),
        ]),
      ),
      V(
        'Icona di una materia',
        (c) => wrap([
          for (final (i, l) in [
            SubjectIcons.algorithms,
            SubjectIcons.programming,
            SubjectIcons.databases,
            SubjectIcons.security,
            SubjectIcons.systems,
          ].indexed)
            AppDuotoneTile(l, tint: tints(c)[i]),
        ]),
      ),
      V(
        'Contorno: da iscriversi, non ancora aperto',
        (c) => wrap([
          for (final d in [false, true])
            CustomPaint(
              painter: AppOutline(
                color: d ? c.colors.mutedForeground : c.colors.primary,
                dashed: d,
              ),
              child: SizedBox.square(
                dimension: 56,
                child: Center(
                  child: AppIcon(
                    AppIcons.exam,
                    size: 26,
                    color: d ? c.colors.mutedForeground : c.colors.primaryText,
                  ),
                ),
              ),
            ),
        ]),
      ),
    ],
  );
  board(
    'Righe',
    'Righe e gruppi',
    'AppTileGroup e AppTile per ciò che si tocca, DetailRows e InfoTileGroup per ciò che si legge.',
    [
      V(
        'Gruppo che si tocca',
        (c) => AppTileGroup(
          label: 'Certificati',
          children: [
            AppTile(
              title: 'Autocertificazioni',
              subtitle: 'Carriera, esami, piano e tasse',
              leading: AppIcon.tinted(
                AppIcons.selfCertification,
                tint: c.colors.violet,
              ),
              onPress: none,
            ),
            AppTile(
              title: 'Certificati',
              subtitle: 'Con marca da bollo',
              leading: AppIcon.tinted(AppIcons.certificate, tint: c.colors.sun),
              onPress: none,
            ),
            const AppTile(
              title: 'Esci',
              leading: AppIcon(AppIcons.logout),
              destructive: true,
              onPress: none,
            ),
          ],
        ),
      ),
      V(
        'Fatti da leggere',
        (_) => const DetailRows(
          rows: [
            DetailRow('Durata', '2 ore'),
            DetailRow('Percorso', 'Informatica [F1A] - 3 anno'),
            DetailRow('Codice', 'F1A23'),
          ],
        ),
      ),
      V(
        'Dati con etichetta',
        (_) => const InfoTileGroup(
          label: 'Contatti',
          entries: [
            InfoEntry('Telefono', '000 0000000', icon: AppIcons.phone),
            InfoEntry('Residenza', '', icon: AppIcons.place),
          ],
        ),
      ),
      V(
        'Sezioni che si aprono',
        (_) => const ExpandableGroup(
          children: [
            ExpandableSection(
              title: 'Programma',
              initiallyOpen: true,
              child: AppText(
                'Modello relazionale, SQL, progettazione concettuale e logica.',
              ),
            ),
            ExpandableSection(title: 'Prerequisiti', child: SizedBox()),
          ],
        ),
      ),
      V(
        'Titolo di sezione',
        (_) => const SectionHeader('I tuoi prossimi esami', onPress: none),
      ),
    ],
  );
  board(
    'Schede',
    'Schede',
    'AppCard piatta, SheetCard per un esito, BookmarkCard per ciò che lo studente ha segnato, StubCard per una scadenza, TicketCard per ciò che si mostra o si paga, FactPair per i due fatti di una pagina.',
    [
      V(
        'Scheda',
        (_) => AppCard(
          child: const AppText(
            'Ancora nessun voto. Il primo è dietro l’angolo!',
            variant: AppTextVariant.bodyStrong,
          ),
        ),
      ),
      V(
        'Scheda con tinta',
        (c) => AppCard(
          tint: c.colors.mint,
          child: AppText(
            'Tutto pagato',
            variant: AppTextVariant.bodyStrong,
            color: c.colors.mint.foreground,
          ),
        ),
      ),
      V(
        'Foglio con voto',
        (c) => SheetCard(
          label: 'Esito da accettare',
          title: 'Statistica e analisi dei dati',
          line: 'Entro 10 giorni',
          figure: '28',
          tint: c.colors.violet,
          onPress: none,
        ),
      ),
      V(
        'Più fogli insieme',
        (c) => SheetCard(
          label: '2 esiti',
          title: 'Statistica e analisi dei dati',
          line: 'E un altro esame',
          icon: AppIcons.results,
          tint: c.colors.violet,
          behind: c.colors.sun,
          onPress: none,
        ),
      ),
      V(
        'Foglio senza voto',
        (c) => SheetCard(
          label: 'Esito',
          title: 'Sistemi operativi',
          line: 'Puoi riprovare',
          icon: AppIcons.retake,
          tint: c.colors.peach,
          onPress: none,
        ),
      ),
      for (final many in [false, true])
        V(
          many ? 'Pagina con segnalibro, più esami' : 'Pagina con segnalibro',
          (c) => BookmarkCard(
            label: many ? 'Iscrizioni aperte per 2 esami' : 'Iscrizioni aperte',
            title: 'Algoritmi e strutture dati',
            line: many
                ? 'Fino al 2 febbraio, e un altro esame'
                : 'Fino al 2 febbraio',
            tint: c.colors.mint,
            stacked: many,
            onPress: none,
          ),
        ),
      V(
        'Biglietto con matrice',
        (c) => StubCard(
          label: 'Tasse da pagare',
          figure: '412,00 €',
          line: 'Scadenza 28/02/2027',
          icon: AppIcons.fees,
          tint: c.colors.sun,
          onPress: none,
        ),
      ),
      V(
        'Biglietto',
        (c) => TicketCard(
          tint: c.colors.violet,
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.caption('Posto', color: c.colors.violet.foreground),
              const AppText('B 42', variant: AppTextVariant.metric),
            ],
          ),
          bottom: const AppText(
            'Domani, 10:00 – 11:00',
            variant: AppTextVariant.bodyStrong,
          ),
        ),
      ),
      V(
        'Due fatti',
        (_) => const FactPair(
          Fact(label: 'Inizio', value: '10:30', note: 'Fine 12:30'),
          Fact(label: 'Aula', value: 'Beta', note: '120 posti'),
        ),
      ),
    ],
  );
  board(
    'Navigazione',
    'Navigazione',
    'AppBottomNav, SectionTabs, BandHeader, AppDetailHeader. La barra in basso non cambia mai; le tab restano ferme sotto la barra di stato.',
    [
      V(
        'Barra in basso',
        (_) => AppBottomNav(
          index: 0,
          onChange: (_) {},
          items: const [
            AppNavItem(
              label: 'Home',
              icon: AppIcons.home,
              activeIcon: AppIcons.homeActive,
            ),
            AppNavItem(
              label: 'Lezioni',
              icon: AppIcons.timetable,
              activeIcon: AppIcons.timetableActive,
            ),
            AppNavItem(
              label: 'Carriera',
              icon: AppIcons.career,
              activeIcon: AppIcons.careerActive,
            ),
            AppNavItem(
              label: 'Biblioteche',
              icon: AppIcons.library,
              activeIcon: AppIcons.libraryActive,
            ),
          ],
        ),
      ),
      V(
        'Tab di una pagina, con contatore',
        (_) => SectionTabs(
          index: 0,
          onChange: (_) {},
          tabs: const [
            SectionTab(label: 'Oggi', icon: AppIcons.timetable),
            SectionTab(label: 'Appelli', icon: AppIcons.examSessions),
            SectionTab(label: 'Avvisi', icon: AppIcons.notice, count: 3),
            SectionTab(label: 'Laboratori', icon: AppIcons.event),
          ],
        ),
      ),
      V(
        'Barra di una pagina interna',
        (c) => BandHeader(color: c.colors.artSky, title: 'Prenotazione'),
      ),
      V(
        'Barra semplice',
        (_) => const AppDetailHeader(title: 'Ricevuta', onBack: none),
      ),
    ],
  );
  board(
    'Attesa',
    'Attesa e stati',
    'AppSkeleton mentre arrivano i dati, AppSpinner per un’azione, StateMessage quando non c’è nulla o qualcosa non va.',
    [
      V(
        'Blocchi di caricamento',
        (_) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton(width: 180, height: 24),
            SizedBox(height: 12),
            AppSkeleton(height: 96, radius: 20),
          ],
        ),
      ),
      V(
        'Rotella: sm, md, lg',
        (_) => wrap(const [
          AppSpinner(size: AppSpinnerSize.sm),
          AppSpinner(),
          AppSpinner(size: AppSpinnerSize.lg),
        ]),
      ),
      V(
        'Avanzamento',
        (_) => const AppProgressBar(
          value: 96 / 180,
          semanticLabel: '96 CFU su 180',
        ),
      ),
      V(
        'Vuoto',
        (_) => const EmptyState(
          title: 'Nessun avviso',
          message: 'Quando ne arriva uno lo trovi qui.',
        ),
      ),
      V('Errore', (_) => const ErrorState(onRetry: none)),
    ],
  );
  overlay(
    'FinestraAvviso',
    (c) => showAppDialog(
      context: c,
      title: 'Credenziali non valide',
      message: 'Controlla email e password',
      icon: AppIcons.error,
    ),
  );
  overlay(
    'FinestraConferma',
    (c) => showAppConfirmDialog(
      context: c,
      title: 'Annulli la prenotazione?',
      message: 'Il posto torna libero per gli altri.',
      confirmLabel: 'Annulla prenotazione',
      cancelLabel: 'Tienila',
      icon: AppIcons.cancel,
      destructive: true,
    ),
  );
  overlay(
    'FoglioScelta',
    (c) => showAppChoice(
      c,
      title: 'Anno',
      choice: AppChoice(
        options: const ['2026/2027', '2025/2026', '2024/2025'],
        selected: 0,
        onSelect: (_) {},
      ),
    ),
  );
}
