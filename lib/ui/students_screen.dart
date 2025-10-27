import 'package:flutter/material.dart';
import '../models/list_etudiants.dart';
import '../models/scol_list.dart';
import '../util/dbuse.dart';
import 'list_student_dialog.dart';

class StudentsScreen extends StatefulWidget {
  final ScolList scolList;

  const StudentsScreen(this.scolList, {Key? key}) : super(key: key);

  @override
  State<StudentsScreen> createState() => _StudentsScreenState(this.scolList);
}

class _StudentsScreenState extends State<StudentsScreen> {
  final ScolList scolList;
  final dbuse helper = dbuse();
  List<ListEtudiants> studentsList = [];
  bool isDataLoaded = false;
  late ListEtudiantDialog dialog;

  _StudentsScreenState(this.scolList);

  @override
  void initState() {
    super.initState();
    dialog = ListEtudiantDialog();
    // Chargement initial des données
    _loadStudents();
  }

  // Charge les étudiants de la classe
  Future<void> _loadStudents() async {
    await helper.openDb();

    // Récupère les étudiants pour cette classe
    List<ListEtudiants> students =
    await helper.getEtudiantsByClass(scolList.codClass);

    setState(() {
      studentsList = students;
      isDataLoaded = true;
    });
  }

  // Affiche le dialogue pour ajouter ou modifier un étudiant
  void _showStudentDialog(ListEtudiants student, bool isNew) async {
    final result = await showDialog<ListEtudiants>(
      context: context,
      builder: (BuildContext context) {
        return dialog.buildDialog(
          context,
          student,
          isNew,
        );
      },
    );

    // Si le dialogue retourne un résultat (l'étudiant a été sauvegardé/modifié)
    if (result != null) {
      // Recharge la liste complète pour mettre à jour l'affichage
      _loadStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Le dialog est initialisé dans initState, mais la ligne est souvent répétée dans build
    // pour garantir la disponibilité si l'état est recréé.
    dialog = ListEtudiantDialog();

    return Scaffold(
      appBar: AppBar(
        title: Text(scolList.nomClass),
      ),
      body: isDataLoaded
          ? studentsList.isEmpty
          ? const Center(
        child: Text('Aucun étudiant dans cette classe'),
      )
          : ListView.builder(
        itemCount: studentsList.length,
        itemBuilder: (BuildContext context, int index) {
          ListEtudiants student = studentsList[index];
          return Dismissible(
            // Clé unique pour Dismissible
            key: Key(student.nom + student.id.toString()),
            onDismissed: (direction) {
              String strName = student.nom;
              // Supprime de la base de données
              helper.deleteEtudiant(student.id);

              setState(() {
                // Supprime de la liste locale pour un feedback immédiat
                studentsList.removeAt(index);
              });

              // Affiche un SnackBar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("$strName supprimé")),
              );
            },
            // Fond affiché lors du glissement (optionnel)
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20.0),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            direction: DismissDirection.endToStart, // Glissement de droite à gauche
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card(
                child: ListTile(
                  title: Text(student.nom),
                  subtitle: Text(
                    // Utilisation des données de l'étudiant
                    'Prenom: ${student.prenom} - Date Nais: ${student.datNais}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      // Affiche le dialogue pour modification
                      _showStudentDialog(student, false);
                    },
                  ),
                  onTap: () {
                    // On peut ajouter une action sur le tap de la ListTile si nécessaire
                    _showStudentDialog(student, false);
                  },
                ),
              ),
            ),
          );
        },
      )
          : const Center(child: CircularProgressIndicator()), // Indicateur de chargement

      // Bouton flottant pour ajouter un nouvel étudiant
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Crée un nouvel étudiant avec l'ID de la classe actuelle (codClass)
          ListEtudiants newStudent = ListEtudiants(0, scolList.codClass, '', '', '');
          // Affiche le dialogue pour l'ajout
          _showStudentDialog(newStudent, true);
        },
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add),
      ),
    );
  }

/*
  Future<void> showData(int idList) async {
    await helper.openDb();
    studentsList = await helper.getEtudiants(idList);
    setState(() {
      studentsList = studentsList;
    });
  }
  */
// Note: La méthode showData est ici commentée car elle semble être une ancienne
// méthode de chargement des données. La méthode _loadStudents fait le même travail
// mais en utilisant getEtudiantsByClass pour être plus précise pour cette vue.
// Je la laisse en commentaire car elle est visible sur la photo.
}