import 'package:material_ui/material_ui.dart';

class EmptyAdvancedInfo extends StatelessWidget {
  final String message;

  const EmptyAdvancedInfo({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      ),
    );
  }
}
