import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:flutter/material.dart';

class DiscoveryPage extends StatefulWidget {

  final DiscoveryViewModel viewModel;
  const DiscoveryPage({super.key, required this.viewModel});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPage();
}

class _DiscoveryPage extends State<DiscoveryPage> {
  
  @override
   void initState(){
    super.initState();
    widget.viewModel.loadVolunteering();
  }
  
  @override
 
  
  Widget build(BuildContext context) {
    // recibe la data de viewModel para usarla dentro de _DiscoveryPage
    DiscoveryViewModel viewModel = widget.viewModel;
    return ListenableBuilder(
        listenable: viewModel,
        builder: (context, child){
          if(viewModel.isLoading){
            return Center(
              
              child: CircularProgressIndicator()
              );
          }

          return ListView.builder(itemCount: viewModel.volunteering.length, 
            itemBuilder:(context, index) {

            Volunteering volunteering = viewModel.volunteering[index];
            return SafeArea(
              child: Card(
                child: Column(
                  spacing: 5,
                 children: [
                   Column(
                    spacing: 4,
                     children: [
                      Text(volunteering.titulo),
                      Image.asset(
                        volunteering.image,
                      
                      ),
                     
                     ],
                   ),
                 ]
                ),
              ),
            );
          },);


        }
      );
  }
}