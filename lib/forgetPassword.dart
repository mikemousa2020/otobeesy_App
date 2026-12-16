import 'dart:convert';
import 'package:flutter/material.dart';
import 'callApi.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  _ForgetPasswordState createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSuccess = false;
  String _resultMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'برجاء ادخال البريد الالكترونى';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isSuccess = false;
      _resultMessage = '';
    });

    try {
      final response = await resetPasswordSendEmail(email);
      final decoded = json.decode(response.body);
      final message = decoded?.toString() ?? '';

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (response.statusCode == 200 && message.isEmpty) {
          _isSuccess = true;
          _resultMessage = 'تم ارسال رابط تغيير كلمة السر الى بريدك الالكترونى';
        } else {
          _isSuccess = false;
          _resultMessage = message.isNotEmpty ? message : 'حدث خطأ، حاول مرة أخرى';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSuccess = false;
        _resultMessage = 'حدث خطأ في الاتصال بالسيرفر';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myAppBar('إعاده ضبط كلمه السر'),
      body: Center(
          child: Container(
        height: 450,
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: <Widget>[
            logo(),
            const SizedBox(height: 20),
            const Text('إعاده ضبط كلمه السر',
                style: TextStyle(fontSize: 20), textAlign: TextAlign.center),
            const SizedBox(height: 10),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'البريد الالكترونى',
                contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(32)),
              ),
            ),
            const SizedBox(height: 20),
            if (_resultMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Text(
                  _resultMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isSuccess ? Colors.green : Colors.red,
                    fontSize: 15,
                  ),
                ),
              ),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RawMaterialButton(
                    fillColor: Colors.red,
                    splashColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 0),
                    onPressed: _sendResetEmail,
                    shape: const StadiumBorder(),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text('ارسل رابط تغيير كلمه السر',
                            style:
                                TextStyle(fontSize: 20, color: Colors.white)),
                      ],
                    ),
                  ),
          ],
        ),
      )),
    );
  }
}
