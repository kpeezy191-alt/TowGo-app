
import 'package:driver_app/Assistants/assistant_methods.dart';
import 'package:driver_app/global/global.dart';
import 'package:driver_app/models/user_ride_request_information.dart';
import 'package:driver_app/screens/new_trip_screen.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class NotificationDialogBox extends StatefulWidget {

  UserRideRequestInformation? userRideRequestDetails;

  NotificationDialogBox({this.userRideRequestDetails});

  @override
  State<NotificationDialogBox> createState() => _NotificationDialogBoxState();
}

class _NotificationDialogBoxState extends State<NotificationDialogBox> {
  @override
  Widget build(BuildContext context) {

   bool darkTheme = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        margin: EdgeInsets.all(8),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: darkTheme ? Colors.black : Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              onlineDriverData.car_type == "Car" ? "images/Car.png"
                 : onlineDriverData.car_type == "Truck" ? "images/Truck.png"
                 : "",
            ),

            SizedBox(height: 10,),

            //title
            Text("New Ride Request",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: darkTheme ?  Colors.amber.shade400 : Colors.blue,
            ),
          ),

          SizedBox(height: 14,),

          Divider(
            height: 2,
            thickness: 2,
            color: darkTheme ? Colors.amber.shade400: Colors.blue,
          ),

          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset("images.pick.png",
                    width: 30,
                    height: 30,
                    ),
                  
                

                SizedBox(width: 10,),

                Expanded(
                  child: Container(
                    child: Text(
                      widget.userRideRequestDetails!.originAddress!,
                      style: TextStyle(
                        fontSize: 16,
                        color:  darkTheme ? Colors.amber.shade400 : Colors.blue,
                      ),
                    ),
                  )
                ),
              ],
            ),
              

            SizedBox(height: 20,),
                

                Row(
                  children: [
                    Image.asset("images/destination.png",
                      width: 30,
                      height: 30,
                    ),
                     
                     SizedBox(width: 10,),

                     Expanded(
                      child: Container(
                        child: Text(
                          widget.userRideRequestDetails!.destinationAddress!,
                          style: TextStyle(
                            fontSize: 16,
                            color: darkTheme ? Colors.amber.shade400 : Colors.blue,
                          ),
                        ),
                      ),
                    ),
                  ],
                )


              ],
            ),
          ),

          Divider(
            height: 2,
            thickness: 2,
            color: darkTheme ? Colors.amber.shade400 : Colors.blue,
          ),

          //button for cancelling and accepting the ride request
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
               ElevatedButton(
               onPressed: () async {
                await audioPlayer.stop();

                if (context.mounted) {
                Navigator.pop(context);
                 }
               },
                 style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.red,
                ),
                  child: Text(
                      "CANCEL",
                  style: TextStyle(fontSize: 15),
                  ),
                 ),

                  SizedBox(width: 20,),
                  
                  ElevatedButton(
                     onPressed: () async {
                     await audioPlayer.stop();
                     acceptRideRequest(context);
                   },
                      style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      ),
                      child: Text(
                         "ACCEPT",
                        style: TextStyle(fontSize: 15),
                        ),
                      ),
                  ],
                 ),
                )

          ],
        ),
      ),
    );
  }


  acceptRideRequest(BuildContext context){

    FirebaseDatabase.instance.ref()
    .child("drivers")
    .child(firebaseAuth.currentUser!.uid)
    .child("newRideStatus")
    .once()
    .then((snap)
    {
        if(snap.snapshot.value == "idle"){
          FirebaseDatabase.instance.ref().child("drivers").child(firebaseAuth.currentUser!.uid).child("newRideStatus").set("accepted");
        
           AssistantMethods.pauseLiveLocationUpdates();

           //trip started now - send driver to new tripscreen
           Navigator.push(context, MaterialPageRoute(builder: (c) => NewTripScreen(
            userRideRequestDetails: widget.userRideRequestDetails,
           )));
        }
        else { 
          Fluttertoast.showToast(msg: "This Ride Request does not exist.");
        }
    });
  }
}