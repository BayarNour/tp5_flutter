import 'package:flutter/material.dart';
import 'package:tp5/util/dbuse.dart';
import 'package:tp5/models/scol_list.dart';
import 'package:tp5/models/list_etudiants.dart';
import 'package:tp5/ui/students_screen.dart';
import 'package:tp5/ui/scol_list_dialog.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classes List',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ShList(),
    );
  }
}

class ShList extends StatefulWidget {
  const ShList({Key? key}) : super(key: key);

  @override
  State<ShList> createState() => _ShListState();
}

class _ShListState extends State<ShList> {
  List<ScolList> scolList = [];
  final dbuse helper = dbuse();
  bool isDataLoaded = false;
  late ScolListDialog dialog;

  @override
  void initState() {
    super.initState();
    dialog = ScolListDialog();
    _loadData();
  }

  Future<void> _loadData() async {
    await helper.openDb();

    // Insert classes if they don't exist
    ScolList list1 = ScolList(11, "DSI31", 30);
    await helper.insertClass(list1);

    ScolList list2 = ScolList(12, "DSI32", 26);
    await helper.insertClass(list2);

    ScolList list3 = ScolList(13, "DSI33", 28);
    await helper.insertClass(list3);

    ScolList list4 = ScolList(14, "TI12", 25);
    await helper.insertClass(list4);

    // Insert students
    String datee = '22-04-2021';

    ListEtudiants etud = ListEtudiants(1, 11, "Ali", "Ben Mohamed", datee);
    await helper.insertEtudiants(etud);

    etud = ListEtudiants(2, 12, "Salah", "Ben Salah", datee);
    await helper.insertEtudiants(etud);

    etud = ListEtudiants(3, 12, "Slim", "Ben Slim", datee);
    await helper.insertEtudiants(etud);

    etud = ListEtudiants(4, 13, "Foulen", "Ben Foulen", datee);
    await helper.insertEtudiants(etud);

    // Get classes from database
    List<ScolList> classes = await helper.getClasses();

    setState(() {
      scolList = classes;
      isDataLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class list'),
      ),
      body: isDataLoaded
          ? ListView.builder(
        itemCount: scolList.length,
        itemBuilder: (BuildContext context, int index) {
          return Dismissible(
            key: Key(scolList[index].nomClass),
            onDismissed: (direction) {
              String strName = scolList[index].nomClass;
              helper.deleteClass(scolList[index].codClass);
              setState(() {
                scolList.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("$strName deleted")),
              );
            },
            child: ListTile(
              title: Text(scolList[index].nomClass),
              leading: CircleAvatar(
                backgroundColor: Colors.blue,
                child: Text(
                  scolList[index].codClass.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return dialog.buildDialog(
                        context,
                        scolList[index],
                        false,
                      );
                    },
                  );
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        StudentsScreen(scolList[index]),
                  ),
                );
              },
            ),
          );
        },
      )
          : const Center(child: CircularProgressIndicator()),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return dialog.buildDialog(
                context,
                ScolList(0, '', 0),
                true,
              );
            },
          );
        },
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add),
      ),
    );
  }
}