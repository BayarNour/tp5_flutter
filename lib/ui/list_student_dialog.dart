import 'package:flutter/material.dart';
import '../models/list_etudiants.dart';
import '../util/dbuse.dart';

class ListEtudiantDialog {
  final txtNom = TextEditingController();
  final txtPrenom = TextEditingController();
  final txtDateNais = TextEditingController();

  Widget buildDialog(
      BuildContext context,
      ListEtudiants student,
      bool isNew,
      ) {
    if (!isNew) {
      txtNom.text = student.nom;
      txtPrenom.text = student.prenom;
      txtDateNais.text = student.datNais;
    }

    return AlertDialog(
      title: Text((isNew) ? 'New student' : 'Edit student'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30.0),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: txtNom,
              decoration: const InputDecoration(
                hintText: 'Student Name',
              ),
            ),
            TextField(
              controller: txtPrenom,
              decoration: const InputDecoration(
                hintText: 'First name',
              ),
            ),
            TextField(
              controller: txtDateNais,
              decoration: const InputDecoration(
                hintText: 'Date naissance',
              ),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            student.nom = txtNom.text;
            student.prenom = txtPrenom.text;
            student.datNais = txtDateNais.text;

            dbuse helper = dbuse();
            helper.insertEtudiants(student);
            Navigator.pop(context);
          },
          child: const Text('Save student'),
        ),
      ],
    );
  }
}