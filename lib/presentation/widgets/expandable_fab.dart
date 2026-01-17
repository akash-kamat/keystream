import 'package:flutter/material.dart';
import '../../core/utils/haptics_service.dart';

class ExpandableFab extends StatefulWidget {
  final VoidCallback onText;
  final VoidCallback onUpload;
  final VoidCallback onUrl;

  const ExpandableFab({
    super.key,
    required this.onText,
    required this.onUpload,
    required this.onUrl,
  });

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab> {
  bool _isExpanded = false;

  void _toggle() {
    HapticsService.tap();
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Backdrop to close when tapping outside (optional, could be full screen stack)
        // Here we just handle the FAB itself.
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          width: 56,
            height: _isExpanded ? 240 : 56,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: _isExpanded
                ? SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: SizedBox(
                      height: 240,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _FabOption(
                            icon: Icons.upload_file_rounded,
                            tooltip: 'Upload Document',
                            onTap: () {
                              _toggle();
                              widget.onUpload();
                            },
                          ),
                          _FabOption(
                            icon: Icons.link_rounded,
                            tooltip: 'Import URL',
                            onTap: () {
                              _toggle();
                              widget.onUrl();
                            },
                          ),
                          _FabOption(
                            icon: Icons.edit_note_rounded,
                            tooltip: 'Paste Text',
                            onTap: () {
                              _toggle();
                              widget.onText();
                            },
                          ),
                          InkWell(
                            onTap: _toggle,
                            borderRadius: BorderRadius.circular(28),
                            child: SizedBox(
                              width: 56,
                              height: 56,
                              child: Icon(
                                Icons.close_rounded,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : InkWell(
                    onTap: _toggle,
                    borderRadius: BorderRadius.circular(28),
                    child: Center(
                      child: Icon(
                        Icons.add_rounded,
                        size: 28,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _FabOption extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _FabOption({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(
            icon,
            color: theme.colorScheme.onPrimaryContainer,
            size: 24,
          ),
        ),
      ),
    );
  }
}
