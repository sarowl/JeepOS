import 'package:material_ui/material_ui.dart';

const primary = Color(0xff286199);
const primaryTint = Color(0xffeaf1ff);
const ink = Color(0xff181c20);
const muted = Color(0xff434750);
const line = Color(0xffd0d4dc);
const panel = Color(0xfff6f7f9);
const green = Color(0xff146c2e);
const greenTint = Color(0xffe6f4ea);
const amber = Color(0xffda7635);
const pagePadding = EdgeInsets.all(16);
const mono = TextStyle(fontFamily: 'Fragment Mono', fontSize: 14);
const displayStyle = TextStyle(
  fontFamily: 'Bricolage Grotesque',
  fontWeight: FontWeight.w700,
  fontSize: 32,
  height: 1.125,
  letterSpacing: -.5,
);
const labelStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 12);

final jeepTheme = ThemeData(
  fontFamily: 'Spline Sans',
  colorScheme: ColorScheme.fromSeed(seedColor: primary).copyWith(
    primary: primary,
    surface: Colors.white,
    onSurface: ink,
    onSurfaceVariant: muted,
    outline: const Color(0xff6a6f78),
    error: const Color(0xffba1a1a),
  ),
  scaffoldBackgroundColor: Colors.white,
  textTheme: const TextTheme(
    headlineSmall: TextStyle(
      fontFamily: 'Bricolage Grotesque',
      fontSize: 26,
      height: 32 / 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -.25,
    ),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14, height: 1.4),
  ),
  inputDecorationTheme: InputDecorationTheme(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: line, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
  ),
);

class MobileFrame extends StatelessWidget {
  const MobileFrame({
    super.key,
    required this.body,
    this.header,
    this.footer,
    this.width = 448,
  });

  final Widget body;
  final Widget? header;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: footer == null,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: footer == null
        ? null
        : SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: SizedBox(width: double.infinity, child: footer),
              ),
            ),
          ),
  );
}

class BusMark extends StatelessWidget {
  const BusMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: primary,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Icon(
      Icons.directions_bus_outlined,
      size: size * .54,
      color: Colors.white,
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.positive = false});

  final String text;
  final bool positive;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: positive ? greenTint : primaryTint,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: line),
    ),
    child: Text(
      text,
      style: mono.copyWith(fontSize: 12, color: positive ? green : primary),
    ),
  );
}

class ScreenCard extends StatelessWidget {
  const ScreenCard({
    super.key,
    required this.child,
    this.borderColor = line,
    this.color = Colors.white,
    this.padding = pagePadding,
  });

  final Widget child;
  final Color borderColor;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: borderColor, width: 1.5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}

class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child, this.bottom = true});

  final Widget child;
  final bool bottom;

  @override
  Widget build(BuildContext context) => Container(
    padding: pagePadding,
    decoration: BoxDecoration(
      border: Border(
        top: bottom ? const BorderSide(color: line) : BorderSide.none,
        bottom: bottom ? BorderSide.none : const BorderSide(color: line),
      ),
    ),
    child: child,
  );
}

class OperatorPage extends StatelessWidget {
  const OperatorPage({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.tag = 'POS OPERATOR',
    this.back = false,
    this.footer,
  });

  final String title;
  final String description;
  final Widget child;
  final String tag;
  final bool back;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => MobileFrame(
    body: CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (back) ...[const BackButton(), const SizedBox(width: 4)],
                    const BusMark(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Jeep OS',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Tag(tag),
                  ],
                ),
                const SizedBox(height: 24),
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(description, style: const TextStyle(color: muted)),
                const SizedBox(height: 24),
                ScreenCard(child: child),
              ],
            ),
          ),
        ),
        if (footer != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: footer!,
              ),
            ),
          ),
      ],
    ),
  );
}

String? requiredField(String? value) =>
    value == null || value.trim().isEmpty ? 'Required' : null;

String? newPassword(String? value) =>
    (value?.length ?? 0) < 8 ? 'Use at least 8 characters' : null;

class OperatorField extends StatefulWidget {
  const OperatorField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.initialValue,
    this.onSaved,
    this.onChanged,
    this.validator = requiredField,
    this.password = false,
    this.numericStyle = false,
    this.keyboard,
    this.capitalization = TextCapitalization.none,
    this.trailing,
  });

  final String label;
  final String hint;
  final IconData icon;
  final String? initialValue;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool password;
  final bool numericStyle;
  final TextInputType? keyboard;
  final TextCapitalization capitalization;
  final Widget? trailing;

  @override
  State<OperatorField> createState() => _OperatorFieldState();
}

class _OperatorFieldState extends State<OperatorField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.trailing != null)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(widget.label, style: labelStyle)),
            Flexible(child: widget.trailing!),
          ],
        )
      else ...[
        Text(widget.label, style: labelStyle),
        const SizedBox(height: 6),
      ],
      Semantics(
        label: widget.label,
        child: TextFormField(
          initialValue: widget.initialValue,
          onSaved: widget.onSaved,
          onChanged: widget.onChanged,
          validator: widget.validator,
          obscureText: widget.password && !_visible,
          autocorrect: !widget.password,
          enableSuggestions: !widget.password,
          keyboardType: widget.keyboard,
          textCapitalization: widget.capitalization,
          style: widget.numericStyle ? mono : const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: Icon(widget.icon, size: 20),
            suffixIcon: widget.password
                ? IconButton(
                    tooltip: _visible ? 'Hide password' : 'Show password',
                    onPressed: () => setState(() => _visible = !_visible),
                    icon: Icon(
                      _visible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                  )
                : null,
          ),
        ),
      ),
    ],
  );
}
