import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering_repository.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_repository_impl.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_page.dart';
import 'package:block_voluntariado/feature/discovery/presentation/discovery_view_model.dart';
import 'package:block_voluntariado/feature/volunteering/presentation/volunteering_page.dart';
import 'package:flutter/material.dart';

class Mainpage extends StatefulWidget {
  
  const new({super.key});

  @override
  State<Mainpage> createState() => _MainpageState();
}

class _MainpageState extends State<Mainpage> {

  int selectedIndex = 0;

  late final List<Widget> pages;
  late final DiscoveryViewModel viewModel;
  late final GetVolunteeringUseCase useCase;
  late final Volunteeringrepository repository;
  @override
   void initState(){
    super.initState();
    repository = Volunteeringrepositoryimpl();
    useCase = GetVolunteeringUseCase(repository: repository);
    viewModel = DiscoveryViewModel(useCase: useCase);
    pages = [
      DiscoveryPage(viewModel: viewModel,),
      const Center(child: Text("Mis Voluntariados")),
      const VolunteeringPage(),
    ];
  }


  @override
 
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) {
         setState(() {
            selectedIndex = value;
         });
        },
        destinations:[
          NavigationDestination(icon: Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore) , label: "Explore"),
          NavigationDestination(icon: Icon(Icons.folder_copy_outlined), selectedIcon: Icon(Icons.folder_copy), label: "Volunteering"),
          NavigationDestination(icon: Icon(Icons.add_circle_outline),selectedIcon: Icon(Icons.add_circle), label: "Add"),
        
      ] 
     
      ),

    );
  }
}