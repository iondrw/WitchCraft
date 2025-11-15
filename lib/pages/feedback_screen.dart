import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  Map<String, dynamic> feedbackJson = {};
  final Map<String, int> ratings = {};
  final TextEditingController userController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    final String response = await rootBundle.loadString(
      'assets/encuesta_valoracion.json',
    );
    setState(() {
      feedbackJson = json.decode(response);
    });
  }

  Future<void> sendFeedback() async {
    String user = userController.text.trim();
    if (user.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa tu nombre')),
      );
      return;
    }

    StringBuffer message = StringBuffer();
    message.writeln('Usuario: $user\n');

    feedbackJson.forEach((section, questions) {
      message.writeln('=== $section ===');
      for (var q in questions) {
        int val = ratings[q['titulo']] ?? 0;
        message.writeln('${q['titulo']}');
        message.writeln('Respuesta: $val estrellas\n');
      }
    });

    String username = 'f.f.ortega40@gmail.com';
    String password = 'zajh vzfz dodv eveb';

    final smtpServer = gmail(username, password);

    final emailMessage = Message()
      ..from = Address(username, 'WitchCraft App')
      ..recipients.add('f.f.ortega40@gmail.com')
      ..subject = 'Retroalimentación WitchCraft'
      ..text = message.toString();

    try {
      final sendReport = await send(emailMessage, smtpServer);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback enviado correctamente')),
      );
    } on MailerException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar feedback: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Tu opinión')),
      body: feedbackJson.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [Color(0xFF0B1020), Color(0xFF241233)]
                      : [Color(0xFFF3E8FF), Color(0xFFEDE7F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ListView(
                children: [
                  TextField(
                    controller: userController,
                    decoration: const InputDecoration(
                      labelText: 'Tu nombre o identificación',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...feedbackJson.entries.map((sectionEntry) {
                    String section = sectionEntry.key;
                    List questions = sectionEntry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...questions.map<Widget>((q) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                q['titulo'],
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: List.generate(6, (index) {
                                  return IconButton(
                                    icon: Icon(
                                      index <= (ratings[q['titulo']] ?? 0)
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        ratings[q['titulo']] = index;
                                      });
                                    },
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Min: ${q['min']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Max: ${q['max']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const Divider(),
                            ],
                          );
                        }).toList(),
                        const SizedBox(height: 16),
                      ],
                    );
                  }).toList(),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.send),
                      label: const Text('Enviar retroalimentación'),
                      onPressed: sendFeedback,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
