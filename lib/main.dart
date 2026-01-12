import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class AppColors {
  static const Color background = Color(0xFF0D1F12);
  static const Color displayBg = Color(0xFF142B19);
  static const Color primaryText = Color(0xFFE8F5E9);
  static const Color secondaryText = Color(0xFF4CAF50);

  static const Color btnNormal = Color(0xFF1B5E20);
  static const Color btnFunction = Color(0xFF2E7D32);
  static const Color btnAction = Color(0xFF69F0AE);
  static const Color btnTextNormal = Colors.white;
  static const Color btnTextAction = Colors.black;
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const CalculatorHome(),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  String _expression = "";
  String _result = "0";

  final List<String> _buttons = [
    "C",
    "DEL",
    "(",
    ")",
    "sin",
    "cos",
    "log",
    "/",
    "7",
    "8",
    "9",
    "*",
    "4",
    "5",
    "6",
    "-",
    "1",
    "2",
    "3",
    "+",
    "√",
    "0",
    ".",
    "=",
  ];

  void _handleInput(String value) {
    setState(() {
      switch (value) {
        case "C":
          _clear();
          break;
        case "DEL":
          _delete();
          break;
        case "=":
          _evaluate();
          break;
        default:
          _append(value);
      }
    });
  }

  void _clear() {
    _expression = "";
    _result = "0";
  }

  void _delete() {
    if (_expression.isNotEmpty) {
      if (_expression.endsWith("sqrt(")) {
        _expression = _expression.substring(0, _expression.length - 5);
      } else {
        _expression = _expression.substring(0, _expression.length - 1);
      }
    }
  }

  void _append(String value) {
    final operators = ["+", "-", "*", "/"];

    if (value == ".") {
      if (_expression.isEmpty ||
          operators.contains(_expression.characters.last)) {
        _expression += "0.";
        return;
      }
      List<String> parts = _expression.split(RegExp(r'[+\-*/()]'));
      if (parts.last.contains(".")) return;
    }

    if (operators.contains(value)) {
      if (_expression.isEmpty) {
        _expression = "0$value";
        return;
      }
      if (operators.contains(_expression.characters.last)) {
        _expression = _expression.substring(0, _expression.length - 1) + value;
        return;
      }
    }

    if (value == "√") {
      _expression += "sqrt(";
      return;
    }

    _expression += value;
  }

  void _evaluate() {
    if (_expression.isEmpty) return;

    try {
      String finalInput = _expression;

      if (finalInput.contains("/0")) {
        final List<String> parts = finalInput.split("/");
        for (int i = 0; i < parts.length - 1; i++) {
          if (parts[i + 1].startsWith("0") &&
              (parts[i + 1].length == 1 ||
                  !RegExp(
                    r'[1-9]',
                  ).hasMatch(parts[i + 1].split(RegExp(r'[+\-*]'))[0]))) {
            _result = "Деление на 0";
            return;
          }
        }
      }

      Parser p = Parser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.isInfinite || eval.isNaN) {
        _result = "Ошибка";
      } else {
        _result = eval % 1 == 0 ? eval.toInt().toString() : eval.toString();
      }
    } catch (e) {
      _result = "Ошибка";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: DisplayPanel(expression: _expression, result: _result),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: KeypadGrid(buttons: _buttons, onTap: _handleInput),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DisplayPanel extends StatelessWidget {
  final String expression;
  final String result;
  const DisplayPanel({
    super.key,
    required this.expression,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.displayBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondaryText.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              expression,
              style: const TextStyle(
                fontSize: 24,
                color: AppColors.secondaryText,
                fontFamily: 'Courier',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            result,
            style: const TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class KeypadGrid extends StatelessWidget {
  final List<String> buttons;
  final Function(String) onTap;
  const KeypadGrid({super.key, required this.buttons, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: buttons.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.3,
      ),
      itemBuilder: (context, index) => CalculatorButton(
        text: buttons[index],
        onPressed: () => onTap(buttons[index]),
      ),
    );
  }
}

class CalculatorButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const CalculatorButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(40),
        child: Container(
          decoration: BoxDecoration(
            color: (text == "=" || text == "C")
                ? AppColors.btnAction
                : (["DEL", "(", ")", "sin", "cos", "log", "√"].contains(text)
                      ? AppColors.btnFunction
                      : AppColors.btnNormal),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: (text == "=" || text == "C")
                    ? AppColors.btnTextAction
                    : AppColors.btnTextNormal,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
