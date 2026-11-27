import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const ink = Color(0xFF071521);
const panel = Color(0xFF102433);
const panel2 = Color(0xFF142D3D);
const mint = Color(0xFF42E0B5);
const muted = Color(0xFF91A6B5);
const gold = Color(0xFFE7C989);

void main() => runApp(const InversaApp());

class InversaApp extends StatelessWidget {
  const InversaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: mint,
      brightness: Brightness.dark,
      surface: panel,
    );
    return MaterialApp(
      title: 'INVERSA 15',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: ink,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardTheme(
          color: panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF1C3A4B)),
          ),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  int wallet = 0;
  int invested = 0;
  final List<Movement> movements = [
    Movement('Cuenta creada', 'Bienvenido a INVERSA 15', DateTime.now(), 0, false),
  ];

  String money(int n) {
    final s = n.abs().toString();
    final out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write('.');
      out.write(s[i]);
    }
    return '${n < 0 ? '-' : ''}\$${out.toString()}';
  }

  void addMovement(String title, String detail, int amount, {bool credit = true}) {
    setState(() {
      if (credit) {
        wallet += amount;
      } else {
        wallet -= amount;
        invested += amount;
      }
      movements.insert(0, Movement(title, detail, DateTime.now(), amount, credit));
    });
  }

  void showRecharge() {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DemoActionSheet(
        title: 'Agregar fondos de prueba',
        subtitle: 'Selecciona un monto para simular una recarga. No se realiza ningún pago.',
        icon: Icons.account_balance_wallet_outlined,
        actionLabel: 'Simular recarga',
        onConfirm: (amount) {
          Navigator.pop(ctx);
          addMovement('Recarga de demostración', 'Fondos virtuales · No es dinero real', amount);
          _toast('Recarga de demostración registrada');
        },
      ),
    );
  }

  void showInvest() {
    if (wallet < 50000) {
      _toast('Necesitas al menos \$50.000 de saldo DEMO para esta simulación.');
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DemoActionSheet(
        title: 'Simular participación',
        subtitle: 'Esta acción solo mueve saldo ficticio. No constituye una inversión ni genera rendimientos.',
        icon: Icons.auto_graph_rounded,
        actionLabel: 'Confirmar simulación',
        fixedAmount: 50000,
        onConfirm: (amount) {
          if (amount > wallet) {
            Navigator.pop(ctx);
            _toast('Saldo DEMO insuficiente.');
            return;
          }
          Navigator.pop(ctx);
          addMovement('Participación DEMO', 'Proyecto de ejemplo · Sin rendimiento', amount, credit: false);
          _toast('Simulación registrada correctamente');
        },
      ),
    );
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(wallet: wallet, invested: invested, money: money,
          onRecharge: showRecharge, onInvest: showInvest, movements: movements),
      ProjectsPage(onInvest: showInvest),
      ActivityPage(movements: movements, money: money),
      const ProfilePage(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: const Color(0xFF0B1C29),
        indicatorColor: mint.withOpacity(.15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Proyectos'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Actividad'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Perfil'),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final int wallet, invested;
  final String Function(int) money;
  final VoidCallback onRecharge, onInvest;
  final List<Movement> movements;
  const DashboardPage({super.key, required this.wallet, required this.invested,
    required this.money, required this.onRecharge, required this.onInvest, required this.movements});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(children: [
          Container(
            height: 42, width: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [mint, Color(0xFF1B9B88)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.account_balance_rounded, color: ink, size: 23),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('INVERSA 15', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2.1, fontSize: 17)),
            Text('Tu espacio financiero', style: TextStyle(color: muted, fontSize: 11)),
          ])),
          IconButton(
            onPressed: () => showDialog(context: context, builder: (_) => const AlertDialog(
              title: Text('Centro de notificaciones'),
              content: Text('Estás al día. Esta versión es una demostración y no procesa operaciones reales.'),
            )),
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white70),
          ),
        ]),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF174A4B), Color(0xFF102A3A), Color(0xFF0D2231)],
            ),
            border: Border.all(color: mint.withOpacity(.25)),
            boxShadow: [BoxShadow(color: mint.withOpacity(.07), blurRadius: 28, offset: const Offset(0, 12))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('SALDO DISPONIBLE', style: TextStyle(color: Color(0xFFB7D5D0), fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
                child: const Text('DEMO', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
            ]),
            const SizedBox(height: 10),
            Text('${money(wallet)} COP', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.8)),
            const SizedBox(height: 22),
            Row(children: [
              _metric('CAPITAL EN SIMULACIÓN', money(invested)),
              const Spacer(),
              const Icon(Icons.shield_moon_outlined, color: mint, size: 25),
            ]),
            const SizedBox(height: 17),
            const Divider(color: Color(0x3358BBA8)),
            const Row(children: [
              Icon(Icons.info_outline, color: mint, size: 14),
              SizedBox(width: 7),
              Expanded(child: Text('Saldo virtual. No representa fondos depositados.', style: TextStyle(color: Color(0xFFB7D5D0), fontSize: 10))),
            ]),
          ]),
        ),
        const SizedBox(height: 19),
        Row(children: [
          Expanded(child: _ActionButton(icon: Icons.add_rounded, label: 'Recargar DEMO', primary: true, onTap: onRecharge)),
          const SizedBox(width: 11),
          Expanded(child: _ActionButton(icon: Icons.trending_up_rounded, label: 'Simular inversión', primary: false, onTap: onInvest)),
        ]),
        const SizedBox(height: 27),
        const SectionTitle(title: 'Resumen de cuenta', trailing: 'Vista general'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _StatCard(label: 'Disponible', value: money(wallet), icon: Icons.wallet_outlined)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(label: 'En simulación', value: money(invested), icon: Icons.show_chart_rounded)),
        ]),
        const SizedBox(height: 27),
        const SectionTitle(title: 'Actividad reciente', trailing: 'Últimos movimientos'),
        const SizedBox(height: 10),
        if (movements.isEmpty)
          const EmptyState(text: 'Aquí aparecerán tus movimientos de demostración.')
        else
          ...movements.take(3).map((m) => MovementTile(movement: m, money: money)),
        const SizedBox(height: 20),
        const DemoNotice(),
      ],
    );
  }

  Widget _metric(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: muted, fontSize: 9, letterSpacing: 1.1)),
    const SizedBox(height: 5),
    Text('$value COP', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  ]);
}

class ProjectsPage extends StatelessWidget {
  final VoidCallback onInvest;
  const ProjectsPage({super.key, required this.onInvest});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const PageHeader(eyebrow: 'OPORTUNIDADES', title: 'Explora proyectos', subtitle: 'Conoce cómo se vería el catálogo de proyectos en la versión de prueba.'),
    const SizedBox(height: 18),
    const DemoNotice(),
    const SizedBox(height: 16),
    ProjectCard(title: 'Comercio local', category: 'EJEMPLO EDUCATIVO', description: 'Caso ilustrativo de financiación de inventario para un pequeño comercio.', tag: 'En revisión', icon: Icons.storefront_rounded),
    const SizedBox(height: 12),
    ProjectCard(title: 'Servicios productivos', category: 'EJEMPLO EDUCATIVO', description: 'Ejemplo de un proyecto de servicios con ingresos sujetos a resultados.', tag: 'Borrador', icon: Icons.handyman_outlined),
    const SizedBox(height: 18),
    OutlinedButton.icon(onPressed: onInvest, icon: const Icon(Icons.science_outlined), label: const Text('Probar flujo de participación DEMO')),
    const SizedBox(height: 10),
    const Text('Los proyectos son ficticios. No hay ofertas abiertas, captación de recursos ni promesa de rentabilidad.', style: TextStyle(color: muted, fontSize: 11, height: 1.5)),
  ]);
}

class ActivityPage extends StatelessWidget {
  final List<Movement> movements;
  final String Function(int) money;
  const ActivityPage({super.key, required this.movements, required this.money});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const PageHeader(eyebrow: 'TRAZABILIDAD', title: 'Tu actividad', subtitle: 'Historial de operaciones realizadas en este dispositivo.'),
    const SizedBox(height: 20),
    const DemoNotice(),
    const SizedBox(height: 15),
    if (movements.isEmpty) const EmptyState(text: 'Aún no hay movimientos.')
    else ...movements.map((m) => MovementTile(movement: m, money: money)),
  ]);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const PageHeader(eyebrow: 'CUENTA', title: 'Tu perfil', subtitle: 'Configuración y seguridad de la experiencia demo.'),
    const SizedBox(height: 22),
    Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
      CircleAvatar(radius: 27, backgroundColor: mint.withOpacity(.15), child: const Icon(Icons.person_rounded, color: mint, size: 28)),
      const SizedBox(width: 13),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Usuario de prueba', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        SizedBox(height: 4),
        Text('Perfil local · Sin verificación', style: TextStyle(color: muted, fontSize: 11)),
      ])),
      const Icon(Icons.verified_user_outlined, color: gold),
    ]))),
    const SizedBox(height: 14),
    _ProfileRow(icon: Icons.lock_outline, title: 'Seguridad', subtitle: 'Controles disponibles en futuras versiones'),
    _ProfileRow(icon: Icons.description_outlined, title: 'Documentos y condiciones', subtitle: 'Información de demostración'),
    _ProfileRow(icon: Icons.support_agent_rounded, title: 'Centro de ayuda', subtitle: 'Canales de atención por configurar'),
    _ProfileRow(icon: Icons.info_outline, title: 'Acerca de INVERSA 15', subtitle: 'Versión 1.0.0 · Entorno demo'),
    const SizedBox(height: 15),
    const DemoNotice(),
  ]);
}

class DemoActionSheet extends StatefulWidget {
  final String title, subtitle, actionLabel;
  final IconData icon;
  final int? fixedAmount;
  final ValueChanged<int> onConfirm;
  const DemoActionSheet({super.key, required this.title, required this.subtitle, required this.icon,
    required this.actionLabel, required this.onConfirm, this.fixedAmount});
  @override
  State<DemoActionSheet> createState() => _DemoActionSheetState();
}

class _DemoActionSheetState extends State<DemoActionSheet> {
  int selected = 50000;
  final options = [50000, 100000, 250000, 500000];
  String fmt(int n) => '\$${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  @override
  Widget build(BuildContext context) => SafeArea(child: Padding(
    padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + MediaQuery.of(context).viewInsets.bottom),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5)))),
      const SizedBox(height: 22),
      Row(children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: mint.withOpacity(.12), borderRadius: BorderRadius.circular(15)), child: Icon(widget.icon, color: mint)),
        const SizedBox(width: 12),
        Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
      ]),
      const SizedBox(height: 10),
      Text(widget.subtitle, style: const TextStyle(color: muted, height: 1.5, fontSize: 12)),
      const SizedBox(height: 20),
      if (widget.fixedAmount == null) ...[
        const Text('Selecciona el monto', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: options.map((v) => ChoiceChip(
          label: Text(fmt(v)), selected: selected == v,
          onSelected: (_) => setState(() => selected = v),
          selectedColor: mint.withOpacity(.2),
          side: BorderSide(color: selected == v ? mint : Colors.white12),
        )).toList()),
      ] else
        Container(width: double.infinity, padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel2, borderRadius: BorderRadius.circular(14)), child: Text('${fmt(widget.fixedAmount!)} COP', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(
        onPressed: () => widget.onConfirm(widget.fixedAmount ?? selected),
        style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink, padding: const EdgeInsets.symmetric(vertical: 16)),
        child: Text(widget.actionLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
      )),
      const SizedBox(height: 8),
      const Center(child: Text('SIMULACIÓN · NO SE MUEVE DINERO REAL', style: TextStyle(color: gold, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.bold))),
    ]),
  ));
}

class Movement {
  final String title, detail;
  final DateTime date;
  final int amount;
  final bool credit;
  Movement(this.title, this.detail, this.date, this.amount, this.credit);
}

class MovementTile extends StatelessWidget {
  final Movement movement;
  final String Function(int) money;
  const MovementTile({super.key, required this.movement, required this.money});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(width: 38, height: 38, decoration: BoxDecoration(color: mint.withOpacity(.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(movement.credit ? Icons.south_west_rounded : Icons.north_east_rounded, color: mint, size: 19)),
      title: Text(movement.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      subtitle: Text(movement.detail, style: const TextStyle(fontSize: 10, color: muted)),
      trailing: Text(movement.amount == 0 ? '—' : '${movement.credit ? '+' : '-'}${money(movement.amount)}',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: movement.credit ? mint : Colors.white70)),
    ),
  );
}

class ProjectCard extends StatelessWidget {
  final String title, category, description, tag;
  final IconData icon;
  const ProjectCard({super.key, required this.title, required this.category, required this.description, required this.tag, required this.icon});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: mint.withOpacity(.12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: mint, size: 23)),
      const Spacer(),
      Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: gold.withOpacity(.1), borderRadius: BorderRadius.circular(20)), child: Text(tag, style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.bold))),
    ]),
    const SizedBox(height: 16),
    Text(category, style: const TextStyle(color: mint, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.bold)),
    const SizedBox(height: 5),
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 7),
    Text(description, style: const TextStyle(color: muted, fontSize: 12, height: 1.5)),
  ])));
}

class PageHeader extends StatelessWidget {
  final String eyebrow, title, subtitle;
  const PageHeader({super.key, required this.eyebrow, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 12),
    Text(eyebrow, style: const TextStyle(color: mint, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
    const SizedBox(height: 7),
    Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -.5)),
    const SizedBox(height: 7),
    Text(subtitle, style: const TextStyle(color: muted, fontSize: 12, height: 1.5)),
  ]);
}

class SectionTitle extends StatelessWidget {
  final String title, trailing;
  const SectionTitle({super.key, required this.title, required this.trailing});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
    Text(trailing, style: const TextStyle(color: muted, fontSize: 10)),
  ]);
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.primary, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(height: 52, child: primary
    ? FilledButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))))
    : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), style: OutlinedButton.styleFrom(foregroundColor: mint, side: BorderSide(color: mint.withOpacity(.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)))));
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: mint, size: 20),
    const SizedBox(height: 13),
    Text(label, style: const TextStyle(color: muted, fontSize: 10)),
    const SizedBox(height: 5),
    Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  ])));
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _ProfileRow({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(icon, color: mint),
    title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 10)),
    trailing: const Icon(Icons.chevron_right, color: muted),
  ));
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)), child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 12)));
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: gold.withOpacity(.07), borderRadius: BorderRadius.circular(15), border: Border.all(color: gold.withOpacity(.2))),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline_rounded, color: gold, size: 17),
      SizedBox(width: 9),
      Expanded(child: Text('ENTORNO DE DEMOSTRACIÓN. No se reciben depósitos, no se custodia dinero y no se ofrecen inversiones ni rendimientos. Los saldos y proyectos son ficticios.', style: TextStyle(color: Color(0xFFE4D8B9), fontSize: 10, height: 1.5))),
    ]),
  );
}
