import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddExercisePage extends StatelessWidget {
  AddExercisePage({super.key});

  final FirestoreService firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Exercise"),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: firestoreService.getProdutos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Text('Erro: ${snapshot.error}');
          }
          var exercises = snapshot.data ?? [];
      
          return ListView.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              var exercise = exercises[index];
              final List<dynamic> bodyParts = exercise['bodyParts'];
              final List<dynamic> secondaryMuscles = exercise['secondaryMuscles'];
              final List<dynamic> instructions = exercise['instructions'];

              return Container(
                width: double.infinity,
                margin: EdgeInsets.all(5.0),
                padding: EdgeInsets.all(10.0),
                color: Colors.teal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Nome: ${exercise['nome']}"),
                    Text("BodyParts: ", style: TextStyle(fontWeight: FontWeight.bold),),
                    ...bodyParts.map((item) => Text(item?.toString() ?? "null")),
                    Text("SecondaryMuscles: ", style: TextStyle(fontWeight: FontWeight.bold),),
                    ...secondaryMuscles.map((item) => Text(item?.toString() ?? "null")),
                    Text("Instructions: ", style: TextStyle(fontWeight: FontWeight.bold),),
                    ...instructions.map((item) => Text(item?.toString() ?? "null")),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FirestoreService {

  Future<List<Map<String, dynamic>>> getProdutos() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('exercises_pt').limit(5).get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }
}