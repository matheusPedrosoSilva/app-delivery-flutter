import 'package:app_delivery/home_screen.dart';
import 'package:app_delivery/login_screen.dart';
import 'package:app_delivery/pedidos_screen.dart';
import 'package:app_delivery/produtos_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp( 
    MaterialApp( 
      debugShowCheckedModeBanner: false,
      routes: {
        "login":(context)=> LoginScreen(),
        "home":(context)=> HomeScreen(),
        "buscar":(context)=> ProdutosScreen(),
        "pedidos":(context)=> PedidosScreen()
      },
      initialRoute: "login",
    )
  );
}
