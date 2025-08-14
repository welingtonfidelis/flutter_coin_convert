import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const URL = "https://api.hgbrasil.com/finance?format=json&key=cc278cb9";

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final realController = TextEditingController();
  final dollarController = TextEditingController();
  final euroController = TextEditingController();

  double dollar = 0;
  double euro = 0;

  void _clearAll() {
    realController.text = '';
    dollarController.text = '';
    euroController.text = '';
  }

  void realChanged(String text) {
    if (text.isEmpty) {
      _clearAll();
      return;
    }

    double real = double.tryParse(text) ?? 0;
    if (real == 0) return;

    dollarController.text = (real / dollar).toStringAsFixed(2);
    euroController.text = (real / euro).toStringAsFixed(2);
  }

  void dollChanged(String text) {
    if (text.isEmpty) {
      _clearAll();
      return;
    }

    double dollarValue = double.tryParse(text) ?? 0;
    if (dollarValue == 0) return;

    realController.text = (dollarValue * dollar).toStringAsFixed(2);
    euroController.text = (dollarValue * dollar / euro).toStringAsFixed(2);
  }

  void euroChanged(String text) {
    if (text.isEmpty) {
      _clearAll();
      return;
    }

    double euroValue = double.tryParse(text) ?? 0;
    if (euroValue == 0) return;

    realController.text = (euroValue * euro).toStringAsFixed(2);
    dollarController.text = (euroValue * euro / dollar).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('\$ Conversor \$', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: getData(),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.none:
            case ConnectionState.waiting:
              return Center(
                child: Text(
                  'Carregando',
                  style: TextStyle(color: Colors.amber, fontSize: 25),
                  textAlign: TextAlign.center,
                ),
              );

            default:
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Erro ao carregar dados :(',
                    style: TextStyle(color: Colors.amber, fontSize: 25),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              dollar = snapshot.data?['results']['currencies']['USD']['buy'];
              euro = snapshot.data?['results']['currencies']['EUR']['buy'];

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Icon(Icons.monetization_on, size: 150, color: Colors.amber),
                    ),
                    buildTextField(
                      'Reais',
                      'R\$ ',
                      realController,
                      realChanged,
                    ),
                    SizedBox(height: 24),
                    buildTextField(
                      'Dólares',
                      'US\$ ',
                      dollarController,
                      dollChanged,
                    ),
                    SizedBox(height: 24),
                    buildTextField('Euros', '€ ', euroController, euroChanged),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}

Widget buildTextField(
  String label,
  String prefix,
  TextEditingController controller,
  Function(String) onChanged,
) {
  return TextField(
    keyboardType: TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.amber),
      border: OutlineInputBorder(),
      prefix: Text(prefix),
    ),
    style: TextStyle(color: Colors.amber, fontSize: 25),
    controller: controller,
    onChanged: onChanged,
  );
}

Future<Map> getData() async {
  final response = await http.get(Uri.parse(URL));

  return json.decode(response.body);
}
