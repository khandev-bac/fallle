import 'package:flutter/cupertino.dart';

class CustomCupertinoPicker extends StatefulWidget {
  final List<dynamic> items; // can be int or String
  final Function(dynamic) onSelected;
  final dynamic initialValue;

  const CustomCupertinoPicker({
    super.key,
    required this.items,
    required this.onSelected,
    this.initialValue,
  });

  @override
  State<CustomCupertinoPicker> createState() => _CustomCupertinoPickerState();
}

class _CustomCupertinoPickerState extends State<CustomCupertinoPicker> {
  late FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();

    int initialIndex = 0;
    if (widget.initialValue != null) {
      initialIndex = widget.items.indexOf(widget.initialValue);
      if (initialIndex < 0) initialIndex = 0; // fallback if not found
    }

    _controller = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: CupertinoPicker(
        scrollController: _controller,
        itemExtent: 40,
        magnification: 1.2,
        useMagnifier: true,
        onSelectedItemChanged: (index) {
          widget.onSelected(widget.items[index]);
        },
        children: widget.items
            .map(
              (item) => Center(
                child: Text(
                  item.toString(),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
