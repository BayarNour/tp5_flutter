import 'package:flutter/material.dart';
import '../models/scol_list.dart';
import '../util/dbuse.dart';

class ScolListDialog {
  final txtNomClass = TextEditingController();
  final txtNbreEtud = TextEditingController();

  Widget buildDialog(
      BuildContext context,
      ScolList list,
      bool isNew,
      ) {
    if (!isNew) {
      txtNomClass.text = list.nomClass;
      txtNbreEtud.text = list.nbreEtud.toString();
    }

    return AlertDialog(
      title: Text((isNew) ? 'Class list' : 'Edit class list'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30.0),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: txtNomClass,
            decoration: const InputDecoration(
              hintText: 'Class List Name',
            ),
          ),
          TextField(
            controller: txtNbreEtud,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Class list number of students',
            ),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            list.nomClass = txtNomClass.text;
            list.nbreEtud = int.parse(txtNbreEtud.text);
            dbuse helper = dbuse();
            helper.insertClass(list);
            Navigator.pop(context);
          },
          child: const Text('Save class list'),
        ),
      ],
    );
  }
}