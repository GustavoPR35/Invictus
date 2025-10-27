import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddFoodPage extends StatelessWidget {
  AddFoodPage({super.key});

  final FirestoreService firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Food"),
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
          var alimentos = snapshot.data ?? [];
      
          return ListView.builder(
            itemCount: alimentos.length,
            itemBuilder: (context, index) {
              var alimento = alimentos[index];
              return Container(
                width: double.infinity,
                margin: EdgeInsets.all(5.0),
                padding: EdgeInsets.all(10.0),
                color: Colors.teal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alimento['nome']),
                    Text("Calorias: ${alimento['calorias']}"),
                    Text("Carboidratos: ${alimento['carboidratos']}"),
                    Text("Gorduras: ${alimento['gorduras']}"),
                    Text("Proteínas: ${alimento['proteinas']}"),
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
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('alimentos_pt').limit(10).get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }
}