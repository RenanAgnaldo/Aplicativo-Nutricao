import 'package:flutter/material.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:flutter/services.dart';

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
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


class LoginField extends StatefulWidget {
  final String hintText;
  final bool isPasswordField;

  const LoginField({super.key, required this.hintText, this.isPasswordField = false});

  @override
  State<LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<LoginField> {
  bool _senhaVisivel = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 350),
      child: TextFormField(
        decoration: InputDecoration(
          contentPadding: EdgeInsets.all(27),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: Paleta.verde3,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: Paleta.verde,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.black),
          suffixIcon: widget.isPasswordField
              ? IconButton(
                  icon: Icon(
                    _senhaVisivel ? Icons.visibility : Icons.visibility_off,
                    color: Paleta.verde,
                  ),
                  onPressed: () {
                    setState(() {
                      _senhaVisivel = !_senhaVisivel;
                    });
                  },
                )
              : null,
        ),
        style: TextStyle(color: Colors.black),
        obscureText: widget.isPasswordField && !_senhaVisivel,
        textCapitalization: widget.isPasswordField
            ? TextCapitalization.none
            : TextCapitalization.words,
        inputFormatters: widget.isPasswordField
            ? []
            : [CapitalizeWordsFormatter()],
      ),
    );
  }
}