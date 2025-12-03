import 'package:flutter/material.dart';

// ================= WIDGET UMUM =================
class HeaderBack extends StatelessWidget {
  final String title;
  final double fontSize;
  const HeaderBack({super.key, required this.title, this.fontSize = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: Color(0xFF94AE9C), shape: BoxShape.circle),
            child: const Icon(Icons.arrow_back, size: 18, color: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: Colors.black),
        ),
      ],
    );
  }
}

class RowLabelValue extends StatelessWidget {
  final String label;
  final String value;
  final double width;
  final double? fontSize;
  const RowLabelValue({super.key, required this.label, required this.value, this.width = 105, this.fontSize});

  @override
  Widget build(BuildContext context) {
    final fs = fontSize ?? 12.0 * MediaQuery.of(context).textScaleFactor.clamp(1.0, 1.2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelBox(text: label, width: width, fontSize: fs),
        const Text(' :  ', style: TextStyle(color: Colors.white)),
        Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
      ],
    );
  }
}

class LabelBox extends StatelessWidget {
  final String text;
  final double width;
  final double? fontSize;
  const LabelBox({super.key, required this.text, this.width = 105, this.fontSize});

  @override
  Widget build(BuildContext context) {
    final fs = fontSize ?? 12.0 * MediaQuery.of(context).textScaleFactor.clamp(1.0, 1.2);
    return SizedBox(
      width: width,
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: fs)),
    );
  }
}

// === PhotoBox: ukuran & gaya sesuai + bisa di-tap ===
class PhotoBox extends StatelessWidget {
  final ImageProvider? image;
  final VoidCallback? onTap;
  const PhotoBox({super.key, this.image, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 72,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFB9C7BC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 1),
        ),
        alignment: Alignment.center,
        child: image == null
            ? const Icon(Icons.image, color: Colors.white, size: 28)
            : ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image(
            image: image!,
            width: 60,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const BottomNavBar({super.key, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, int index) {
      final active = selectedIndex == index;
      return InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : Colors.black),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.black,
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    return BottomAppBar(
      color: const Color(0xFF819A91),
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            item(Icons.home, 'Beranda', 0),
            item(Icons.history, 'Riwayat', 1),
            item(Icons.notifications, 'Notifikasi', 2),
            item(Icons.logout, 'Logout', 3),
          ],
        ),
      ),
    );
  }
}

// =============== Widgets bantu interaksi teks/link ===============
class BreadcrumbText extends StatefulWidget {
  final String text;
  final VoidCallback? onTap; // null = non-clickable

  const BreadcrumbText({super.key, required this.text, this.onTap});

  @override
  State<BreadcrumbText> createState() => _BreadcrumbTextState();
}

class _BreadcrumbTextState extends State<BreadcrumbText> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final clickable = widget.onTap != null;
    final showUnderline = clickable && _pressed;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: clickable ? (_) => setState(() => _pressed = true) : null,
      onTapUp: clickable
          ? (_) {
        setState(() => _pressed = false);
        widget.onTap!.call();
      }
          : null,
      onTapCancel: clickable ? () => setState(() => _pressed = false) : null,
      child: Text(
        widget.text,
        style: TextStyle(
          fontSize: 12 * MediaQuery.of(context).textScaleFactor.clamp(1.0, 1.2),
          color: Colors.black,
          decoration: showUnderline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.black,
        ),
      ),
    );
  }
}

class PressUnderlineText extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  const PressUnderlineText({super.key, required this.text, required this.onTap});

  @override
  State<PressUnderlineText> createState() => _PressUnderlineTextState();
}

class _PressUnderlineTextState extends State<PressUnderlineText> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final fs = 14.0 * MediaQuery.of(context).textScaleFactor.clamp(1.0, 1.2);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Text(
        widget.text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: fs,
          decoration: _pressed ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.white,
        ),
      ),
    );
  }
}