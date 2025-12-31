import 'package:flutter/material.dart';

class UserHeader extends StatelessWidget{
  final String name;
  final String email;
  final String imageUrl;

  const UserHeader({
    super.key,
    required this.name,
    required this.email,
    required this.imageUrl,
    });                                                                 
  @override 
  Widget build(BuildContext context){
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child:Center(
       child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
         children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                imageUrl,
                ),
              ),
            const SizedBox(height: 12,),
            Text(
              name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold
              ),
            ),
            Text(
              email,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const Divider(),
            
      ],
    ),));
    
  }
}