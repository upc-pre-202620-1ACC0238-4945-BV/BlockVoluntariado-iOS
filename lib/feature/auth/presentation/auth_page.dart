import 'package:block_voluntariado/feature/auth/presentation/login_page.dart';
import 'package:block_voluntariado/feature/auth/presentation/register_page.dart';
import 'package:flutter/material.dart';


class AuthPage extends StatefulWidget {
  const new({super.key});

  @override
  State<AuthPage> createState() => _AuthPage();
}

class _AuthPage extends State<AuthPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(

          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Image.asset("assets/images/LogoBlockVoluntariado2.png",

              ),
            ),


           Padding(
             padding: const EdgeInsets.only(top: 50, bottom: 40),
             child: Column(
              spacing: 20,
               mainAxisAlignment: MainAxisAlignment.center,
               children: [
                
                 Padding(
                   padding: const EdgeInsets.only(right: 20, left: 20),
                   child: FilledButton(onPressed: (){}, child: Text("Registrarse como Voluntario",
                   style: TextStyle(fontSize: 15),
                   )),
                 ),
             
                  Padding(
                    padding: const EdgeInsets.only(right: 20, left: 20),
                    child: FilledButton(onPressed: (){
                     Navigator.push(context, MaterialPageRoute(builder: (context)=> Registerpage()));
                    }, child: Text("Registrarse como ONG",
                    style: TextStyle(fontSize: 15)
                  )),
                 ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20, left: 20),
                    child: SizedBox(
                    child: FilledButton(onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=> LoginPage()));
                    }, child: Text("Iniciar Sesion",
                    style: TextStyle(fontSize: 15)
              ))),
           ),
         
               ],
             ),
           ),

       
           Padding(
             padding: const EdgeInsets.all(0.8),
             child: Row(
              spacing: 30,
              mainAxisAlignment: MainAxisAlignment.center,
                         
              children: [
                       
                IconButton(onPressed: (){}, icon: Image.asset("assets/images/LogoGoogle.png",
                width: 30,
                height: 30,
                )),
             
                IconButton(onPressed: (){}, icon: Image.asset("assets/images/LogoMi.png",
                width: 34,
                height: 34,
                )),
             
                IconButton(onPressed: (){}, icon: Image.asset("assets/images/LogoFb.png",
                width: 31,
                height: 31,
                ))
                            
             
              ],
             
             ),
           )
              
          ],
        
        ),
      ),
    );
  }
}