import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:intl/intl.dart';

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final text = newValue.text
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : word[0].toUpperCase() + word.substring(1))
        .join(' ');

    return newValue.copyWith(
      text: text,
      selection: newValue.selection,
    );
  }
}

class CadastroField extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool isSenha;
  final IconData? prefixIcon;

  const CadastroField({
    super.key,
    this.controller,
    required this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.isSenha = false,
    this.prefixIcon,
  });

  @override
  State<CadastroField> createState() => _CadastroFieldState();
}

class _CadastroFieldState extends State<CadastroField> {
  bool _senhaVisivel = false;

  bool _validateDate(String input) {
    try {
      final date = DateFormat('dd/MM/yyyy').parseStrict(input);
      if (date.isBefore(DateTime(1900)) || date.isAfter(DateTime(2100))) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 350),
      child: TextFormField(
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        obscureText: widget.isSenha && !_senhaVisivel,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(18),
          filled: true,
          fillColor: const Color(0xFFF8FDF9),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Paleta.verde2, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Paleta.verde, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Paleta.vermelho, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Paleta.vermelho, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: Colors.black38),
          prefixIcon: widget.prefixIcon != null
              ? Icon(widget.prefixIcon, color: Paleta.verde, size: 20)
              : null,
          suffixIcon: widget.isSenha
              ? IconButton(
                  icon: Icon(
                    _senhaVisivel ? Icons.visibility : Icons.visibility_off,
                    color: Paleta.verde,
                  ),
                  onPressed: () {
                    setState(() => _senhaVisivel = !_senhaVisivel);
                  },
                )
              : null,
        ),
        style: const TextStyle(color: Colors.black),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Campo obrigatório';
          }
          if (widget.isSenha && value.length < 6) {
            return 'A senha deve ter pelo menos 6 caracteres';
          }
          if (widget.hintText.contains('dd/mm/aaaa')) {
            if (value.length < 10 || !_validateDate(value)) {
              return 'Data inválida. Use o formato dd/mm/aaaa';
            }
          }
          if (widget.keyboardType == TextInputType.emailAddress && !value.contains('@')) {
            return 'Insira um e-mail válido';
          }
  
          return null;
        },
      ),
    );
  }
}