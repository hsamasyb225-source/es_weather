import 'package:flutter/cupertino.dart';

class MyRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final String s;
  const MyRow({super.key, required this.iconColor, required this.s, required this.icon, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 30),
      child: Row(
        children: [
          Icon(icon, color:iconColor, size: 40),
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Text(
              s,
              style: TextStyle(color: textColor, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }
}
