import 'package:block_voluntariado/main_page.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPage();
}

class _LoginPage extends State<LoginPage> {
  bool isHiddenPassword = true;
  @override
  Widget build(BuildContext context) {

    return Scaffold(
       resizeToAvoidBottomInset: false,
     
      body: SafeArea(
        
        child: Column(
        spacing: 10,
        children: [

          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Image.asset("assets/images/LogoProfile.png",
         
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Column(
                spacing: 20,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 20, left: 20),
                    child: TextField(
                      decoration: InputDecoration(
                        hint: Text("Email"),
                        border: OutlineInputBorder()
                      ),
                    ),
                  ),
                
              
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: TextField(
                  obscureText: isHiddenPassword,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hint: Text("Password"),
                    suffixIcon: IconButton(onPressed: (){
                      setState(() {
                        isHiddenPassword = !isHiddenPassword;
                      });

                    }, icon: Icon(isHiddenPassword ? Icons.visibility_off : Icons.visibility)),
                    
                  ),
                ),
              ),
            
            
            
                ],
              ),
            ),
          ),

            Padding(
              padding: const EdgeInsets.only(right: 20, left: 20, bottom: 30),
              child: FilledButton(onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (context)=> Mainpage()));
              }, child: Text("Iniciar Sesion")),
            )

          
        ],


      )
      ),

    );
  }
}