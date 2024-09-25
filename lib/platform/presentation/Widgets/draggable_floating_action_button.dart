import 'package:flutter/material.dart';

class DraggableFloatingActionButton extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon; // Ensure this is properly defined
  final Color backgroundColor; // Ensure this is properly defined

  const DraggableFloatingActionButton({
    Key? key,
    required this.onPressed,
    required this.icon,
    required this.backgroundColor,
  }) : super(key: key);

  @override
  _DraggableFloatingActionButtonState createState() => _DraggableFloatingActionButtonState();
}

class _DraggableFloatingActionButtonState extends State<DraggableFloatingActionButton> {
  Offset position = Offset(200, 500); // Default position

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Draggable(
        child: FloatingActionButton(
          onPressed: widget.onPressed,
          child: Icon(widget.icon, color: Colors.white),
          backgroundColor: widget.backgroundColor,
        ),
        feedback: Material(
          color: Colors.transparent,
          child: FloatingActionButton(
            onPressed: widget.onPressed,
            child: Icon(widget.icon, color: Colors.white.withOpacity(0.5)),
            backgroundColor: widget.backgroundColor.withOpacity(0.5),
          ),
        ),
        onDragEnd: (details) {
          setState(() {
            position = Offset(
                details.offset.dx - (context.size?.width ?? 0) / 2,
                details.offset.dy - (context.size?.height ?? 0) / 2
            );
          });
        },
      ),
    );
  }
}