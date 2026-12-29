import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/sos_alert.dart';
import '../../domain/sos_services.dart';
import '../../domain/sos_settings.dart';
import '../providers/sos_providers.dart';

void showSosMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// "14 Nov 2026 10:15 AM" (21) or, with [dot], "14 Nov 2026 · 10:15 AM" (28).
String alertTime(DateTime t, {bool dot = false}) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final clock =
      '${h.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} '
      '${t.hour < 12 ? 'AM' : 'PM'}';
  return '${t.day} ${months[t.month - 1]} ${t.year}${dot ? ' · ' : ' '}$clock';
}

/// "12 sec ago", "2 min ago".
String ago(DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inSeconds < 60) return '${math.max(0, d.inSeconds)} sec ago';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  return '${d.inHours} h ago';
}

/// The red "Send SOS Alert" button on 21. Swipe it up, or press and hold it
/// for [holdFor] (for users who can't swipe). Screen readers get a
/// double-tap action; the 5-second countdown on 26 still allows cancelling.
class SwipeToSos extends StatefulWidget {
  const SwipeToSos({
    super.key,
    required this.onActivate,
    this.travel = 150,
    this.holdFor = const Duration(seconds: 2),
  });

  final VoidCallback onActivate;

  /// How far up the button can be dragged; past half of it activates.
  final double travel;
  final Duration holdFor;

  @override
  State<SwipeToSos> createState() => _SwipeToSosState();
}

class _SwipeToSosState extends State<SwipeToSos>
    with SingleTickerProviderStateMixin {
  double _drag = 0;
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: widget.holdFor,
  )..addStatusListener(_onHold);

  void _onHold(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _hold.reset();
      _fire();
    }
  }

  void _fire() {
    unawaited(HapticFeedback.heavyImpact());
    setState(() => _drag = 0);
    widget.onActivate();
  }

  void _dragEnd() {
    if (_drag >= widget.travel / 2) {
      _fire();
    } else {
      setState(() => _drag = 0);
    }
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Send SOS alert',
      hint: 'Swipe up, or press and hold for 2 seconds',
      onTap: widget.onActivate,
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onVerticalDragUpdate: (d) => setState(
          () => _drag = (_drag - d.delta.dy).clamp(0, widget.travel),
        ),
        onVerticalDragEnd: (_) => _dragEnd(),
        onVerticalDragCancel: () => setState(() => _drag = 0),
        onLongPressStart: (_) => _hold.forward(from: 0),
        onLongPressEnd: (_) => _hold.reverse(),
        onTap: () => showSosMessage(
          context,
          'Swipe the red button up, or press and hold it, to send SOS.',
        ),
        child: AnimatedContainer(
          duration: Duration(milliseconds: _drag == 0 ? 200 : 0),
          transform: Matrix4.translationValues(0, -_drag, 0),
          child: AnimatedBuilder(
            animation: _hold,
            builder: (context, child) => Container(
              constraints: const BoxConstraints(minHeight: 51),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [_hold.value, _hold.value],
                  colors: const [AppColors.brownDeep, AppColors.sosRedDark],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              alignment: Alignment.center,
              child: child,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '🚨 '),
                  const TextSpan(text: 'Send SOS Alert\n'),
                  TextSpan(
                    text: 'swipe up or hold to activate',
                    style: AppText.nunito(
                      15,
                      weight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: AppText.nunito(
                16,
                weight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded row on 26: icon, label and a status word (never colour alone).
class SosStatusRow extends StatelessWidget {
  const SosStatusRow({
    super.key,
    required this.icon,
    required this.label,
    required this.status,
    required this.statusColor,
  });

  final Widget icon;
  final String label;
  final String status;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$label: $status',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 47),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        decoration: BoxDecoration(
          color: AppColors.quizOption,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            SizedBox(width: 22, child: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppText.outfit(
                  15,
                  weight: FontWeight.w600,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              status,
              style: AppText.outfit(
                13,
                weight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Spinning dashed circle: "in progress" icon on 26.
class DashedCircle extends StatelessWidget {
  const DashedCircle({super.key, this.color = AppColors.rust, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DashedCirclePainter(color),
  );
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    const dashes = 8;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        rect.deflate(1.5),
        i * 2 * math.pi / dashes,
        math.pi / dashes * 0.9,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

/// Countdown ring on 26.
class CountdownRing extends StatelessWidget {
  const CountdownRing({super.key, required this.fraction, required this.child});

  /// 1 = full ring.
  final double fraction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 144,
      child: CustomPaint(
        painter: _RingPainter(fraction),
        child: Center(
          child: Container(
            width: 118,
            height: 118,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);
  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(6);
    final track = Paint()
      ..color = AppColors.sosRingTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0, 1),
      false,
      track
        ..color = AppColors.sosRed
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

/// Whether the map loads OpenStreetMap tiles. Tests turn it off so nothing
/// goes to the network.
final mapTilesProvider = Provider<bool>((ref) => true);

/// OpenStreetMap through flutter_map (no API key). Shows the latest fix, a
/// halo and a dotted trail of earlier fixes.
class SosMap extends ConsumerStatefulWidget {
  const SosMap({super.key, required this.fix, this.height = 279});

  final LocationFix fix;
  final double height;

  @override
  ConsumerState<SosMap> createState() => _SosMapState();
}

class _SosMapState extends ConsumerState<SosMap> {
  final _controller = MapController();
  final List<LatLng> _trail = [];
  bool _ready = false;

  LatLng get _point => LatLng(widget.fix.lat, widget.fix.lng);

  @override
  void initState() {
    super.initState();
    _trail.add(_point);
  }

  @override
  void didUpdateWidget(SosMap old) {
    super.didUpdateWidget(old);
    if (old.fix.lat != widget.fix.lat || old.fix.lng != widget.fix.lng) {
      _trail.add(_point);
      if (_ready) _controller.move(_point, _controller.camera.zoom);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiles = ref.watch(mapTilesProvider);
    return Semantics(
      label: 'Map showing your location: ${widget.fix.label}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: widget.height,
          child: FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _point,
              initialZoom: 16,
              backgroundColor: AppColors.mapLand,
              onMapReady: () => _ready = true,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              if (tiles)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.kinsign.kinsign_ai',
                ),
              if (_trail.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _trail,
                      color: AppColors.mapTrail,
                      strokeWidth: 3,
                      pattern: const StrokePattern.dotted(),
                    ),
                  ],
                ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _point,
                    radius: 32,
                    color: AppColors.mapHalo,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _point,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.location_on,
                      size: 44,
                      color: AppColors.sosRed,
                    ),
                  ),
                ],
              ),
              if (tiles)
                SimpleAttributionLayer(
                  alignment: Alignment.topRight,
                  backgroundColor: AppColors.cream.withValues(alpha: 0.8),
                  builder: (context) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: AppText.outfit(10, color: AppColors.mutedOutfit),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A warm notice with an optional action (no contacts, location off, …).
class SosNotice extends StatelessWidget {
  const SosNotice({
    super.key,
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
    this.style,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle =
        style ?? AppText.nunito(13.5, weight: FontWeight.w600, height: 1.3);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.warnBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.warnText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: textStyle.copyWith(color: AppColors.warnText),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brownDeep,
                minimumSize: const Size(48, 40),
              ),
              child: Text(
                action!,
                style: textStyle.copyWith(
                  fontWeight: FontWeight.w800,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.brownDeep,
                  color: AppColors.brownDeep,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Call 15 · Local Police" buttons. They only open the dialer.
class EmergencyNumberButtons extends ConsumerWidget {
  const EmergencyNumberButtons({super.key, required this.numbers});

  final List<EmergencyNumber> numbers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        for (final (i, n) in numbers.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Call ${n.label}, ${n.number}. Opens the dialer.',
              excludeSemantics: true,
              child: OutlinedButton.icon(
                onPressed: () => ref.read(dialerProvider).dial(n.number),
                icon: const Icon(Icons.call_outlined, size: 18),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Call ${n.number}  ${n.label}'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.sosRedDark,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: AppText.nunito(
                    14,
                    weight: FontWeight.w700,
                    color: AppColors.sosRedDark,
                  ),
                  side: const BorderSide(color: AppColors.sosRedDark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Asks for the 4-digit Guardian PIN. Returns the digits, or null.
Future<String?> askForPin(BuildContext context, {required String title}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _PinDialog(title: title),
    );

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.title});
  final String title;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _controller = TextEditingController();
  String? _error;

  void _submit() {
    final error = Validators.pin(_controller.text);
    if (error != null) return setState(() => _error = error);
    Navigator.pop(context, _controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      title: Text(
        widget.title,
        style: AppText.outfit(20, weight: FontWeight.w700),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Guardian PIN',
          errorText: _error,
          counterText: '',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
        TextButton(onPressed: _submit, child: const Text('Confirm')),
      ],
    );
  }
}

/// Outlined "Call Rescue 1122" (26 and 27). Only opens the dialer.
class CallRescueButton extends ConsumerWidget {
  const CallRescueButton({super.key, this.height = 51});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rescue = ref.watch(sosSettingsProvider).rescue;
    return Semantics(
      button: true,
      label: 'Call ${rescue.label}. Opens the dialer with ${rescue.number}.',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => ref.read(dialerProvider).dial(rescue.number),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.sosRedDark,
            side: const BorderSide(color: AppColors.sosRedDark, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Call ${rescue.label}',
              style: AppText.outfit(
                16,
                weight: FontWeight.w700,
                color: AppColors.sosRedDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Explains why location is needed, then shows the system dialog (or opens
/// settings when it can't be asked again).
Future<void> askForLocation(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.cream,
      title: Text(
        'Share your location in an emergency?',
        style: AppText.outfit(19, weight: FontWeight.w700),
      ),
      content: Text(
        'When you send an SOS, KinSign AI shares your location with your '
        'guardians so they can find you. It is shared only while the SOS is '
        'on, updated every 15 seconds, and stops when you tap “I’m Safe”.\n\n'
        'Without it, your SOS is still sent, just without your location.',
        style: AppText.outfit(14.5, color: AppColors.mutedOutfit, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Not now'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final service = ref.read(locationServiceProvider);
  final current = await service.access();
  if (current == LocationAccess.granted) {
    // Nothing to do.
  } else if (current == LocationAccess.denied) {
    await service.requestAccess();
  } else {
    await service.openSettings(current);
  }
  ref.invalidate(locationAccessProvider);
}

/// "KinSign AI / · SOS ALERTS" header. [outfit] = 26 (Outfit + Courier);
/// otherwise 21 (Nunito + Roboto Mono, hands logo on the right).
/// The Outfit one sits inside the page's 20 px side padding.
class SosHeader extends StatelessWidget {
  const SosHeader({super.key, required this.section, this.outfit = false});

  final String section;
  final bool outfit;

  @override
  Widget build(BuildContext context) {
    final brand = Text(
      AppConstants.appName,
      style: outfit
          ? AppText.outfit(27, weight: FontWeight.w600, height: 1.15)
          : AppText.nunito(26, weight: FontWeight.w700, height: 1.15),
    );
    final label = Text(
      '· $section',
      style: outfit
          ? AppText.courier(14, letterSpacing: 0.4)
          : AppText.robotoMono(14, letterSpacing: 0.6),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(outfit ? 17 : 41, 0, outfit ? 0 : 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: brand),
              if (!outfit)
                ExcludeSemantics(
                  child: Image.asset(AppAssets.translateHands, width: 33),
                ),
            ],
          ),
          SizedBox(height: outfit ? 12 : 20),
          Transform.translate(
            offset: Offset(outfit ? -2 : -9, 0),
            child: label,
          ),
        ],
      ),
    );
  }
}
