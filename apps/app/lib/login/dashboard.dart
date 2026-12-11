import 'package:flutter/material.dart';

const _muted = Color(0xFF8B8F9E);
const _panel = Color(0xFF0C0E17);
const _blue = Color(0xFF1B3FBF);
const _amber = Color(0xFFD99A2B);
const _red = Color(0xFFA31D3C);

TextStyle dashStyle(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
    TextStyle(fontSize: size, color: color, fontWeight: weight, decoration: TextDecoration.none, height: 1.2);

class VelaMark extends StatelessWidget {
  const VelaMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.27),
          gradient: const LinearGradient(colors: [Color(0xFF2754E0), Color(0xFF142E8F)]),
        ),
        child: Text('V', style: dashStyle(size * 0.55, Colors.white, FontWeight.w700)),
      );
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFF04050B),
        child: Stack(
          children: [
            const Positioned(left: 16, top: 24, child: VelaMark(size: 28)),
            Positioned(left: 51, top: 30, child: Text('Vela', style: dashStyle(14, Colors.white, FontWeight.w600))),
            Positioned(left: 94, top: 24, child: _chip('Home', const Color(0xFF14161F), Colors.white)),
            Positioned(left: 165, top: 31, child: Text('Activity', style: dashStyle(11, _muted))),
            Positioned(
              right: 16,
              top: 24,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  key: const ValueKey('sign-out'),
                  onTap: onSignOut,
                  child: _chip('Sign out', const Color(0xFF14161F), Colors.white),
                ),
              ),
            ),
            Positioned(left: 16, top: 76, child: Text('Total balance', style: dashStyle(11, _muted))),
            Positioned(
              left: 16,
              top: 91,
              child: Text(r'$12,480.55', style: dashStyle(27, Colors.white, FontWeight.w600)),
            ),
            Positioned(left: 16, top: 132, child: _card('Everyday', r'$3,240.55', '•••• 4821', _blue, true)),
            Positioned(left: 224, top: 132, child: _card('Travel', r'$1,890.00', '•••• 0917', _amber, false)),
            Positioned(left: 16, top: 256, right: 16, height: 196, child: _spending()),
            Positioned(left: 16, top: 466, right: 16, height: 174, child: _activity()),
          ],
        ),
      );

  Widget _chip(String label, Color background, Color color) => Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
        child: Text(label, style: dashStyle(11, color)),
      );

  Widget _card(String name, String amount, String digits, Color color, bool inUse) => Container(
        width: 196,
        height: 108,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, Colors.black, 0.3)!],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: dashStyle(11)),
                if (inUse)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
                    child: Text('In use', style: dashStyle(9, Colors.black, FontWeight.w600)),
                  ),
              ],
            ),
            const Spacer(),
            Text(amount, style: dashStyle(19, Colors.white, FontWeight.w600)),
            const SizedBox(height: 3),
            Text(digits, style: dashStyle(10, Colors.white70)),
          ],
        ),
      );

  Widget _box(Widget child) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(14)),
        child: child,
      );

  Widget _spending() => _box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Spent this week', style: dashStyle(11, _muted)),
            Text(r'$441.75', style: dashStyle(18, Colors.white, FontWeight.w600)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (day, height, color) in const [
                  ('Mon', 30.0, _blue),
                  ('Tue', 58.0, _amber),
                  ('Wed', 12.0, _red),
                  ('Thu', 14.0, _blue),
                  ('Fri', 96.0, _amber),
                  ('Sat', 86.0, _red),
                  ('Sun', 24.0, _blue),
                ])
                  Column(
                    children: [
                      Container(
                        width: 32,
                        height: height,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                      ),
                      const SizedBox(height: 6),
                      Text(day, style: dashStyle(9, _muted)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _activity() => _box(
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent activity', style: dashStyle(13, Colors.white, FontWeight.w600)),
                Text('See all', style: dashStyle(10, _muted)),
              ],
            ),
            _row(Icons.local_cafe_outlined, _blue, 'Corner Coffee', 'Food · Today', r'−$6.50'),
            _row(Icons.train_outlined, _amber, 'Metro pass', 'Transport · Today', r'−$24.00'),
          ],
        ),
      );

  Widget _row(IconData icon, Color color, String title, String subtitle, String amount) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          children: [
            CircleAvatar(radius: 15, backgroundColor: color, child: Icon(icon, size: 15, color: Colors.white)),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: dashStyle(11.5)), Text(subtitle, style: dashStyle(9.5, _muted))],
            ),
            const Spacer(),
            Text(amount, style: dashStyle(11.5)),
          ],
        ),
      );
}
