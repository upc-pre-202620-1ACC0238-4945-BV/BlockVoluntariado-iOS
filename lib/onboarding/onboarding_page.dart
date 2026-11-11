import 'package:block_voluntariado/feature/auth/presentation/auth_page.dart';
import 'package:flutter/material.dart';


class Onboarding extends StatelessWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Center(
      child: Column(
        children: [

          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Row(
              spacing: 10,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/LogoBlockVoluntariado2.png",
                width: 55,
                height: 55,
                ),
                const Text("BlockVoluntariado",
                style: TextStyle(fontSize: 25 ),
                )
              ],
            
            ),
          ),

          Expanded(child: Image.asset(
            "assets/images/ImageOnboarding.png",
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          )),

          
         

          Padding(
            padding: const EdgeInsets.only(bottom: 30, right: 20, left: 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (context)=> AuthPage()));
              }, child: Text("Empezar"))
              
              ),
          )
        ],
      ),
    ));
  }
}