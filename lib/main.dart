import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: Calculator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Calculator extends StatefulWidget {
  @override
  _CalculatorState createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String _output = "0";
  List <double> _numbers = [];
  List <String> _operations = [];
  List <int> _sqrts = []; // [i1, i2, i3 , ..., in], i - индекс числа из _numbers
  String lastNumber = "0";
  bool _shouldReset = false;
  bool _showBackButton = false;

  void _eval() {
    List<double> numbers = _numbers;
    List<String> operations = _operations;

    int i = 0;

    int count_of_deleted = 0;
    int count_of_operations = operations.length;
    bool exit = false;

    while (_sqrts.isNotEmpty) {
      if (_numbers[_sqrts[0]] < 0) {
        _output = "Ошибка";
        exit = true;
        break;
      }
      else {
        _numbers[_sqrts[0]] = sqrt(_numbers[_sqrts[0]]);
        _sqrts.removeAt(0);
      }
    }

    while (i != count_of_operations) {
      if (exit) break;
      try {
        switch(operations[i - count_of_deleted]) {
          case "**":
            numbers[i - count_of_deleted] = pow(numbers[i - count_of_deleted], numbers[i + 1 - count_of_deleted]).toDouble();
            numbers.removeAt(i + 1 - count_of_deleted);
            operations.removeAt(i - count_of_deleted);
            if (numbers[i - count_of_deleted].isNaN) {
              throw Exception;
            }
            count_of_deleted++;
            break;
          case "sqrt":
            numbers[i - count_of_deleted] = sqrt(numbers[i - count_of_deleted]);
            operations.removeAt(i - count_of_deleted);
            count_of_deleted++;
            break;
        }
      } catch (e) {
        _output = "Ошибка";
        exit = true;
      }
      i++;
    }

    i = 0;
    count_of_deleted = 0;
    count_of_operations = operations.length;

    while (i != count_of_operations) {
      if (exit) break;
      switch(operations[i - count_of_deleted]) {
        case '/':
          if (numbers[i + 1 - count_of_deleted] == 0) {
            exit = true;
            _output = "Ошибка";
          }
          else {
            numbers[i - count_of_deleted] /= numbers[i + 1 - count_of_deleted];
            numbers.removeAt(i + 1 - count_of_deleted);
            operations.removeAt(i - count_of_deleted);
            count_of_deleted++;
          }
          break;
        case '%':
          if (numbers[i + 1 - count_of_deleted] == 0) {
            exit = true;
            _output = "Ошибка";
          }
          else {
            numbers[i - count_of_deleted] %= numbers[i + 1 - count_of_deleted];
            numbers.removeAt(i + 1 - count_of_deleted);
            operations.removeAt(i - count_of_deleted);
            count_of_deleted++;
          }
          break;
        case '×':
           numbers[i - count_of_deleted] *= numbers[i + 1 - count_of_deleted];
           numbers.removeAt(i + 1 - count_of_deleted);
           operations.removeAt(i - count_of_deleted);
           count_of_deleted++;
          break;
      }
      i++;
    }

    if (_output != "Ошибка") {
      i = 0;
      double result = numbers[0];

      while (i != operations.length) {
        switch (operations[i]) {
          case '+':
            result += numbers[i + 1];
            break;
          case '-':
            result -= numbers[i + 1];
        }
        i++;
      }
      if (result % result.floor() == 0) {
        _output = result.floor().toString();
      }
      else {
        _output = result.toStringAsFixed(12);
        _output = _output.replaceAll(r'[()]', '').replaceAll(RegExp(r'0+$'), '').replaceAll(r'\.$', '');
      }
      lastNumber =  _output;

      if (result < 0) _output = '(' + _output + ')';
    }

    if (_output != "Ошибка" && _output.endsWith('.0')) {
      _output = _output.substring(0, _output.length - 2);
    }
  }

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "AC" || buttonText == "←") {
        _handleClearOrBack(buttonText);
      } else if (buttonText == "+/-") {
        _handlePlusMinus();
      } else if (buttonText == "/" || buttonText == "×"
          || buttonText == "-" || buttonText == "+"
          || buttonText == "%" || buttonText == "**") {
        _handleOperation(buttonText);
      } else if (buttonText == "=") {
        _handleEquals();
      } else if (buttonText == "00") {
        _handleDoubleZero();
      } else if (buttonText == "sqrt") {
        _handleSqrt();
      }
      else {
        _handleNumberInput(buttonText);
      }
    });
  }

  void _handleDoubleZero() {
    if (_output != '0') {
      _output += "00";
      lastNumber += "00";
    }
  }

  void _handleClearOrBack(String buttonText) {
    if (buttonText == "AC") {
      _output = "0";
      lastNumber = "0";
      _numbers = [];
      _sqrts = [];
      _operations = [];
      _shouldReset = false;
      _showBackButton = false;
    } else if (buttonText == "←") {
      int count_of_sqrts_of_number = 0;
      if (_sqrts.isNotEmpty) {
        if (_numbers.length == _sqrts[_sqrts.length - 1]) {
          count_of_sqrts_of_number = _sqrts
              .where((index) => index == _numbers.length)
              .length;
        }
      }
      if (_output.length > 1 && (_output != "(-0.)") && !(_output.contains('(-') && _output.length == 4)) {
        if (lastNumber == "" || lastNumber == "-0." || (lastNumber.contains('-') && lastNumber.length == 2)) {
          if (lastNumber == "-0.") {
            _output = _output.substring(0, _output.length - 5);
            lastNumber = "";
          }
          else if (lastNumber.contains('-')) {
            _output = _output.substring(0, _output.length - 4);
            lastNumber = "";
          }
          else {
            double lastNumberDouble = _numbers[_numbers.length - 1];
            if (lastNumberDouble % lastNumberDouble.floor() == 0) {
              lastNumber = lastNumberDouble.floor().toString();
            }
            else {
              lastNumber = _numbers[_numbers.length - 1].toString();
            }
            _operations.removeLast();
            _numbers.removeLast();
            _output = _output.substring(0, _output.length - 1);
          }
        }
        else if (lastNumber.contains('-') && lastNumber.length > 2) {
          lastNumber = lastNumber.substring(0, lastNumber.length - 1);
          _output = _output.substring(0, _output.length - 2) + ")";
        }
        else if (lastNumber.length == 1) {
          if (count_of_sqrts_of_number > 0) {
            _output = _output.substring(0, _output.length - count_of_sqrts_of_number * 6 - 1);
            _sqrts.removeWhere((index) => index == _numbers.length);
          }
          else _output = _output.substring(0, _output.length - 1);
          lastNumber = "";
        }
        else {
          print(count_of_sqrts_of_number);
          if (count_of_sqrts_of_number > 0) {
            _output = _output.substring(0, _output.length - 1 - count_of_sqrts_of_number) + ")" * count_of_sqrts_of_number;
          }
          else _output = _output.substring(0, _output.length - 1);
          lastNumber = lastNumber.substring(0, lastNumber.length - 1);
        }
      } else {
        _output = "0";
        lastNumber = "";
        _showBackButton = false;
      }
    }
  }

  void _handlePlusMinus() {
    if (_output != "0" && _output != "Ошибка" && lastNumber != "") {
      if (lastNumber.startsWith('-')) {
        if (_sqrts.isNotEmpty) {
          if (_numbers.length == _sqrts[0]) {
            int count_of_sqrts_of_number = _sqrts.where((index) => index == _numbers.length).length;
            _output = _output.substring(0, _output.length - lastNumber.length - count_of_sqrts_of_number * 6 - 2) + "sqrt(" * count_of_sqrts_of_number + lastNumber.substring(1) + ")" * count_of_sqrts_of_number;
          }
        }
        else {
          _output = _output.substring(0, _output.length - lastNumber.length - 2) + _output.substring(_output.length - lastNumber.length, _output.length - 1);
        }
        lastNumber = lastNumber.substring(1, lastNumber.length);
      } else {
        if (_sqrts.isNotEmpty) {
          if (_numbers.length == _sqrts[0]) {
            int count_of_sqrts_of_number = _sqrts.where((index) => index == _numbers.length).length;
            _output = _output.substring(0, _output.length - lastNumber.length - count_of_sqrts_of_number * 6) + "sqrt(" * count_of_sqrts_of_number + "(-" + lastNumber + ")" + ")" * count_of_sqrts_of_number;
          }
        }
        else {
          _output = _output.substring(0, _output.length - lastNumber.length) + "(-" + lastNumber + ")";
        }
        lastNumber = "-" + lastNumber;
      }
    }
  }

  void _handleOperation(String buttonText) {
    String lastSymbol = _output[_output.length - 1];
    if ((lastSymbol != '%' && lastSymbol != '×' &&
    lastSymbol != '/' && lastSymbol != '-' &&
    lastSymbol != '+' && lastSymbol != '**')) {
      _numbers.add(double.parse(lastNumber));
      _operations.add(buttonText);
      lastNumber = "";
      _output += buttonText;
    }
    else {
      _output = _output.substring(0, _output.length - 1);
      _output += buttonText;
      _operations.removeLast();
      _operations.add(buttonText);
    }
    _shouldReset = false;
  }

  void _handleEquals() {
    if (_operations.isNotEmpty && lastNumber != "") _numbers.add(double.parse(lastNumber));
    if (_sqrts.isNotEmpty && _operations.isEmpty) _numbers.add(double.parse(lastNumber));
    if ((_output != "Ошибка" && _operations.length == _numbers.length - 1 && _numbers.length >= 2) || _sqrts.isNotEmpty) {
      _eval();
      _shouldReset = true;
      _operations = [];
      _numbers = [];
      _showBackButton = false;
    }
  }

  void _handleSqrt() {
    if (lastNumber != "") {
      _sqrts.add(_numbers.length);
      print(lastNumber);
      int count_of_sqrts_of_number = _sqrts.where((index) => index == _numbers.length).length;
      if (lastNumber.contains('-')) {
        _output = _output.substring(0, _output.length - lastNumber.length - 2 - 6 * (count_of_sqrts_of_number - 1)) + "sqrt(" * count_of_sqrts_of_number + "(" + lastNumber + ")" + ")" * count_of_sqrts_of_number;
      }
      else {
        _output = _output.substring(0, _output.length - lastNumber.length - 6 * (count_of_sqrts_of_number - 1)) + "sqrt(" * count_of_sqrts_of_number + lastNumber + ")" * count_of_sqrts_of_number;
      }
    }
  }

  void _handleNumberInput(String buttonText) {
    if ((_shouldReset || _output == "Ошибка" || _output == "Функция в разработке")
     && buttonText == '.') {
      _output = "0.";
      lastNumber = "0.";
      _shouldReset = false;
    }

    if (_shouldReset || _output == "Ошибка" || _output == "Функция в разработке") {
      _output = "";
      lastNumber = "";
      _shouldReset = false;
    }

    if (_operations.isNotEmpty) {
      if (_output[_output.length - 1] == _operations[_operations.length - 1]
          && buttonText == '.') {
        _output += "0.";
        lastNumber = "0.";
      }
    }

    if (_output == "0" && buttonText != ".") {
      lastNumber = buttonText;
      _output = buttonText;
    }
    else if (_sqrts.isNotEmpty) {
      if (_numbers.length == _sqrts[_sqrts.length - 1]) {
        int count_of_sqrts_of_number = _sqrts.where((index) => index == _numbers.length).length;
        if (lastNumber == "0") {
          lastNumber = buttonText;
          _output = _output.substring(0, _output.length - lastNumber.length - 6 * count_of_sqrts_of_number) + "sqrt(" * count_of_sqrts_of_number + lastNumber + ")" * count_of_sqrts_of_number;
        }
        else {
          lastNumber += buttonText;
          _output = _output.substring(0, _output.length - lastNumber.length + 1 - 6 * count_of_sqrts_of_number) + "sqrt(" * count_of_sqrts_of_number + lastNumber + ")" * count_of_sqrts_of_number;
        }
      }
      else {
        lastNumber += buttonText;
        _output += buttonText;
      }
    }
    else if (lastNumber.contains('-') &&
        ((buttonText == '.' && !lastNumber.contains('.'))
        || buttonText != '.')) {
      lastNumber += buttonText;
      _output = _output.substring(0, _output.length - 1) + buttonText + ')';
    }
    else if ((!lastNumber.contains('.') && buttonText == '.')
    || buttonText != '.') {
      lastNumber += buttonText;
      _output += buttonText;
    }
    _showBackButton = _output != "0";
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final horizontalPadding = screenWidth * 0.04;
    final displayTop = screenHeight * 0.13;
    final displayHeight = screenHeight * 0.16;
    final buttonsTop = screenHeight * 0.4;
    final buttonSize = (screenWidth - (horizontalPadding * 2) - (horizontalPadding * 3)) / 4;
    final buttonMargin = screenHeight * 0.02;
    final displayFontSize = screenWidth * 0.12;
    final buttonFontSize = screenWidth * 0.06;

    Widget _buildSvgButton(String svgAssetPath, {Color backgroundColor = const Color(0xFF232222)}) {
      return Container(
        width: buttonSize, // Обратите внимание: buttonSize должен быть доступен в области видимости
        height: buttonSize,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: Colors.white,
            shape: CircleBorder(),
            padding: EdgeInsets.zero,
            elevation: 2,
          ),
          onPressed: () => _buttonPressed("←"),
          child: SvgPicture.asset(
            svgAssetPath,
            width: 32, // Фиксированный размер или используйте buttonSize * 0.4
            height: 32,
            color: Colors.white,
          ),
        ),
      );
    }

    Widget _buildButton(String buttonText, {Color backgroundColor = const Color(0xFF232222)}) {
      return Container(
        width: buttonSize,
        height: buttonSize,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: Colors.white,
            shape: CircleBorder(),
            padding: EdgeInsets.zero,
            elevation: 2,
          ),
          onPressed: () => _buttonPressed(buttonText),
          child: Text(
            buttonText,
            style: TextStyle(
              fontSize: buttonFontSize,
              fontWeight: FontWeight.normal,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFF120A0A),
      body: SafeArea(
        child: Container(
          width: screenWidth,
          height: screenHeight,
          child: Stack(
            children: [
              Positioned(
                left: horizontalPadding,
                top: displayTop,
                child: Container(
                  width: screenWidth - (horizontalPadding * 2),
                  height: displayHeight,
                  decoration: BoxDecoration(
                    color: Color(0xFF232222),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          _output,
                          style: TextStyle(
                            fontSize: displayFontSize,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                left: horizontalPadding,
                top: buttonsTop,
                child: Container(
                  width: screenWidth - (horizontalPadding * 2),
                  child: Column(
                    children: [
                      Container(
                        margin: EdgeInsets.only(bottom: buttonMargin),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _showBackButton
                                ? _buildSvgButton(
                                'assets/icons/back_icon.svg',
                                backgroundColor: Color(0xFF4F4F4F)
                            )
                                : _buildButton(
                                "AC",
                                backgroundColor: Color(0xFF4F4F4F)
                            ),
                            _buildButton("+/-", backgroundColor: Color(0xFF4F4F4F)),
                            _buildButton("%", backgroundColor: Color(0xFF4F4F4F)),
                            _buildButton("/", backgroundColor: Color(0xFFBD611B)),
                          ],
                        ),
                      ),

                      Container(
                        margin: EdgeInsets.only(bottom: buttonMargin),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildButton("7"),
                            _buildButton("8"),
                            _buildButton("9"),
                            _buildButton("×", backgroundColor: Color(0xFFBD611B)),
                          ],
                        ),
                      ),

                      Container(
                        margin: EdgeInsets.only(bottom: buttonMargin),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildButton("4"),
                            _buildButton("5"),
                            _buildButton("6"),
                            _buildButton("-", backgroundColor: Color(0xFFBD611B)),
                          ],
                        ),
                      ),

                      Container(
                        margin: EdgeInsets.only(bottom: buttonMargin),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildButton("1"),
                            _buildButton("2"),
                            _buildButton("3"),
                            _buildButton("+", backgroundColor: Color(0xFFBD611B)),
                          ],
                        ),
                      ),

                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildButton("sqrt"),
                            _buildButton("0"),
                            _buildButton("."),
                            _buildButton("=", backgroundColor: Color(0xFFBD611B)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}