import 'dart:async';
import 'package:block_voluntariado/feature/discovery/application/get_volunteering_use_case.dart';
import 'package:block_voluntariado/feature/discovery/domain/volunteering.dart';
import 'package:flutter/material.dart';


class DiscoveryViewModel extends ChangeNotifier{

    final GetVolunteeringUseCase useCase;

    DiscoveryViewModel({required this.useCase});

    // estados
    List<Volunteering> volunteering = [];
    bool isLoading = false;
    String? errorMessage;

    // funcion donde cambiaran los estados
    Future<void> loadVolunteering() async{
        isLoading = true;
        notifyListeners();

        volunteering = await useCase.execute();
        isLoading = false;
        notifyListeners();
    }


}