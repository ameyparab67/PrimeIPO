import 'package:flutter/material.dart';

class DynamicTextList extends StatefulWidget {
  final String title;
  final Function(List<String>) onChanged;

  const DynamicTextList({
    super.key,
    required this.title,
    required this.onChanged,
  });

  @override
  State<DynamicTextList> createState() => _DynamicTextListState();
}

class _DynamicTextListState extends State<DynamicTextList> {
  final List<TextEditingController> _controllers = [
    TextEditingController()
  ];

  void _onTextChange(int index) {
    if (index == _controllers.length - 1 &&
        _controllers[index].text.isNotEmpty) {
      setState(() {
        _controllers.add(TextEditingController());
      });
    }

    widget.onChanged(
      _controllers
          .map((c) => c.text.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...List.generate(_controllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: _controllers[index],
                  onChanged: (_) => _onTextChange(index),
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: "Enter point ${index + 1}",
                    border: const OutlineInputBorder(),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
