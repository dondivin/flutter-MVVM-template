import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';

class NeumorphicSelect extends StatefulWidget {
  final List<String> items;
  final String? selectedValue;
  final ValueChanged<String?>? onChanged;
  final String? hint;
  final bool isMultiSelect;
  final bool searchable;
  final String? label;

  const NeumorphicSelect({
    super.key,
    required this.items,
    this.selectedValue,
    this.onChanged,
    this.hint,
    this.isMultiSelect = false,
    this.searchable = false,
    this.label,
  });

  @override
  State<NeumorphicSelect> createState() => _NeumorphicSelectState();
}

class _NeumorphicSelectState extends State<NeumorphicSelect> {
  final LayerLink _layerLink = LayerLink();
  final TextEditingController _searchController = TextEditingController();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  String? _selectedValue;
  final Set<String> _selectedValues = {};
  List<String> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.selectedValue;
    if (widget.isMultiSelect && widget.selectedValue != null) {
      _selectedValues.add(widget.selectedValue!);
    }
    _filteredItems = List.from(widget.items);
  }

  @override
  void didUpdateWidget(NeumorphicSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue) {
      _selectedValue = widget.selectedValue;
    }
    if (oldWidget.items != widget.items) {
      _filteredItems = List.from(widget.items);
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _showOverlay() {
    _filteredItems = List.from(widget.items);
    _searchController.clear();
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _isOpen = false);
  }

  void _onItemSelected(String item) {
    if (widget.isMultiSelect) {
      setState(() {
        if (_selectedValues.contains(item)) {
          _selectedValues.remove(item);
        } else {
          _selectedValues.add(item);
        }
      });
      _overlayEntry?.markNeedsBuild();
      widget.onChanged?.call(_selectedValues.join(', '));
    } else {
      setState(() => _selectedValue = item);
      widget.onChanged?.call(item);
      _removeOverlay();
    }
  }

  void _onSearchChanged(String query) {
    _filteredItems = widget.items
        .where((item) => item.toLowerCase().contains(query.toLowerCase()))
        .toList();
    _overlayEntry?.markNeedsBuild();
  }

  String get _displayText {
    if (widget.isMultiSelect) {
      return _selectedValues.isEmpty
          ? (widget.hint ?? 'Select')
          : _selectedValues.join(', ');
    }
    return _selectedValue ?? widget.hint ?? 'Select';
  }

  bool get _hasSelection {
    return widget.isMultiSelect
        ? _selectedValues.isNotEmpty
        : _selectedValue != null;
  }

  OverlayEntry _buildOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) {
        final theme = NeumorphicTheme.currentTheme(context);
        final baseColor = theme.baseColor;
        final textColor =
            theme.defaultTextColor ?? Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

        return Stack(
          children: [
            GestureDetector(
              onTap: _removeOverlay,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              offset: Offset(0, size.height + 4),
              showWhenUnlinked: false,
              child: Material(
                color: Colors.transparent,
                child: Neumorphic(
                  style: NeumorphicStyle(
                    depth: 4,
                    intensity: 0.65,
                    boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(12),
                    ),
                    color: baseColor,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: 250,
                      maxWidth: size.width,
                      minWidth: size.width,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.searchable)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: TextField(
                              controller: _searchController,
                              onChanged: _onSearchChanged,
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: 'Search...',
                                hintStyle:
                                    TextStyle(color: textColor.withOpacity(0.5)),
                                prefixIcon:
                                    Icon(Icons.search, color: textColor.withOpacity(0.5)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: baseColor,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                        Flexible(
                          child: StatefulBuilder(
                            builder: (context, setDropdownState) {
                              return ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _filteredItems.length,
                                itemBuilder: (context, index) {
                                  final item = _filteredItems[index];
                                  final isSelected = widget.isMultiSelect
                                      ? _selectedValues.contains(item)
                                      : item == _selectedValue;

                                  return InkWell(
                                    onTap: () {
                                      _onItemSelected(item);
                                      setDropdownState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? NeumorphicTheme.accentColor(context)
                                                .withOpacity(0.1)
                                            : Colors.transparent,
                                      ),
                                      child: Row(
                                        children: [
                                          if (widget.isMultiSelect)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(right: 8),
                                              child: Icon(
                                                isSelected
                                                    ? Icons.check_box
                                                    : Icons.check_box_outline_blank,
                                                size: 20,
                                                color: isSelected
                                                    ? NeumorphicTheme.accentColor(
                                                        context)
                                                    : textColor.withOpacity(0.5),
                                              ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              item,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? NeumorphicTheme.accentColor(
                                                        context)
                                                    : textColor,
                                                fontWeight: isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                          if (!widget.isMultiSelect && isSelected)
                                            Icon(
                                              Icons.check,
                                              size: 18,
                                              color:
                                                  NeumorphicTheme.accentColor(context),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = NeumorphicTheme.currentTheme(context).defaultTextColor ??
        Theme.of(context).textTheme.bodyLarge?.color ??
        Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              widget.label!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        CompositedTransformTarget(
          link: _layerLink,
          child: NeumorphicButton(
            onPressed: _toggleDropdown,
            style: NeumorphicStyle(
              depth: _isOpen ? -3 : 4,
              intensity: 0.65,
              boxShape: NeumorphicBoxShape.roundRect(
                BorderRadius.circular(12),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _displayText,
                    style: TextStyle(
                      color: _hasSelection
                          ? textColor
                          : textColor.withOpacity(0.5),
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: textColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
