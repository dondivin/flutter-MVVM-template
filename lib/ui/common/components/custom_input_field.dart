import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';

enum InputType {
  text,
  email,
  password,
  number,
  phone,
  multiline,
  date,
  currency,
  file,
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final cleaned = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final parts = cleaned.split('.');
    if (parts.length > 2) return oldValue;

    String integerPart = parts[0];
    if (integerPart.isEmpty) integerPart = '0';
    final buffer = StringBuffer();
    int count = 0;
    for (int i = integerPart.length - 1; i >= 0; i--) {
      buffer.write(integerPart[i]);
      count++;
      if (count == 3 && i > 0) {
        buffer.write(',');
        count = 0;
      }
    }
    String formatted = buffer.toString().split('').reversed.join();

    if (parts.length == 2) {
      final decimals = parts[1].length > 2 ? parts[1].substring(0, 2) : parts[1];
      formatted = '$formatted.$decimals';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CustomInputField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final InputType inputType;
  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final bool readOnly;
  final bool hasError;
  final double? width;
  final ValueChanged<PlatformFile?>? onFilePicker;
  final bool isUploading;
  final double? uploadingProgress;

  const CustomInputField({
    super.key,
    this.controller,
    this.hintText,
    this.inputType = InputType.text,
    this.obscureText = false,
    this.onToggleVisibility,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.readOnly = false,
    this.hasError = false,
    this.width,
    this.onFilePicker,
    this.isUploading = false,
    this.uploadingProgress,
  });

  @override
  State<CustomInputField> createState() => _CustomInputFieldState();
}

class _CustomInputFieldState extends State<CustomInputField> {
  late FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _hasFocus = _focusNode.hasFocus);
  }

  TextInputType get _keyboardType {
    switch (widget.inputType) {
      case InputType.email:
        return TextInputType.emailAddress;
      case InputType.password:
        return TextInputType.visiblePassword;
      case InputType.number:
      case InputType.currency:
        return const TextInputType.numberWithOptions(decimal: true);
      case InputType.phone:
        return TextInputType.phone;
      case InputType.multiline:
        return TextInputType.multiline;
      case InputType.text:
      case InputType.date:
      case InputType.file:
        return TextInputType.text;
    }
  }

  List<TextInputFormatter> get _inputFormatters {
    switch (widget.inputType) {
      case InputType.number:
        return [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
      case InputType.phone:
        return [FilteringTextInputFormatter.digitsOnly];
      case InputType.currency:
        return [CurrencyInputFormatter()];
      default:
        return [];
    }
  }

  int? get _maxLines {
    if (widget.inputType == InputType.multiline) return 5;
    return 1;
  }

  Future<void> _pickFile() async {
    PermissionStatus status;
    if (Platform.isAndroid) {
      status = await Permission.storage.request();
    } else {
      status = await Permission.photos.request();
    }

    if (!status.isGranted && !status.isLimited) return;

    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      widget.onFilePicker?.call(result.files.first);
      widget.controller?.text = result.files.first.name;
    }
  }

  Widget _buildSuffix() {
    if (widget.inputType == InputType.password) {
      return GestureDetector(
        onTap: widget.onToggleVisibility,
        child: Icon(
          widget.obscureText ? Icons.visibility_off : Icons.visibility,
          color: Theme.of(context).hintColor,
          size: 20,
        ),
      );
    }
    if (widget.inputType == InputType.file) {
      if (widget.isUploading) {
        return SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: widget.uploadingProgress,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
        );
      }
      return GestureDetector(
        onTap: _pickFile,
        child: Icon(
          Icons.attach_file,
          color: Theme.of(context).hintColor,
          size: 20,
        ),
      );
    }
    if (widget.suffixIcon != null) return widget.suffixIcon!;
    return const SizedBox.shrink();
  }

  Widget _buildTextField(ThemeData theme) {
    return widget.inputType == InputType.file
        ? GestureDetector(
            onTap: widget.readOnly ? null : _pickFile,
            child: AbsorbPointer(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: widget.hintText ?? 'Choose a file',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: theme.hintColor),
                ),
              ),
            ),
          )
        : TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            readOnly: widget.readOnly,
            keyboardType: _keyboardType,
            inputFormatters: _inputFormatters,
            maxLines: _maxLines,
            decoration: InputDecoration(
              hintText: widget.hintText,
              border: InputBorder.none,
              hintStyle: TextStyle(color: theme.hintColor),
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = widget.hasError ? Colors.red : Colors.transparent;

    final innerRow = Row(
      children: [
        if (widget.prefixIcon != null) ...[
          widget.prefixIcon!,
          const SizedBox(width: 10),
        ],
        Expanded(child: _buildTextField(theme)),
        _buildSuffix(),
      ],
    );

    if (isNeumorphicStyle) {
      final depth = _hasFocus ? -4.0 : 3.0;
      return SizedBox(
        width: widget.width,
        child: Neumorphic(
          style: NeumorphicStyle(
            depth: depth,
            intensity: 0.65,
            boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
            border: NeumorphicBorder(color: borderColor, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: innerRow,
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.hasError
                ? Colors.red
                : _hasFocus
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
            width: _hasFocus ? 2 : 1,
          ),
          color: theme.colorScheme.surface,
        ),
        child: innerRow,
      ),
    );
  }
}
