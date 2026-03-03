import 'package:driver_app/global/global.dart';
import 'package:driver_app/models/user_ride_request_information.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'notification_dialog_box.dart';

class PushNotificationSystem {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future initializeCloudMessaging(BuildContext context) async {
    //1. Terminated
    //When the app is closed and opened directory from the push notification
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? remoteMessage) {
      if(remoteMessage != null){
        readUserRideRequestInformation(remoteMessage.data["rideRequestId"], context);
      }
    });

    //2. Foreground
    //When the app is open and receives a push notification
    FirebaseMessaging.onMessage.listen((RemoteMessage? remoteMessage) {
     if(remoteMessage != null && remoteMessage.data["rideRequestId"] != null){
     readUserRideRequestInformation(remoteMessage.data["rideRequestId"],context);
     }
  });

    //3. Background
    //When the app is open and receives a push notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? remoteMessage) {
        readUserRideRequestInformation(remoteMessage!.data["rideRequestId"], context);     
    });
  }
    readUserRideRequestInformation(String userRideRequestId, BuildContext context) {

  FirebaseDatabase.instance
      .ref()
      .child("All Ride Requests")
      .child(userRideRequestId)
      .once()
      .then((snapData) {

    if (snapData.snapshot.value == null) {
      Fluttertoast.showToast(msg: "Ride request does not exist");
      return;
    }

    audioPlayer.setAsset("music/music_notification.mp3");
    audioPlayer.play();

    Map data = snapData.snapshot.value as Map;

    double originLat = double.parse(data["origin"]["latitude"]);
    double originLng = double.parse(data["origin"]["longitude"]);
    String originAddress = data["originAddress"];

    double destinationLat = double.parse(data["destination"]["latitude"]);
    double destinationLng = double.parse(data["destination"]["longitude"]);
    String destinationAddress = data["destinationAddress"];

    String userName = data["userName"];
    String userPhone = data["userPhone"];

    String? rideRequestId = snapData.snapshot.key;

    UserRideRequestInformation userRideRequestDetails =
        UserRideRequestInformation();

    userRideRequestDetails.originLatLng =
        LatLng(originLat, originLng);

    userRideRequestDetails.originAddress = originAddress;

    userRideRequestDetails.destinationLatLng =
        LatLng(destinationLat, destinationLng);

    userRideRequestDetails.destinationAddress = destinationAddress;

    userRideRequestDetails.userName = userName;
    userRideRequestDetails.userPhone = userPhone;
    userRideRequestDetails.rideRequestId = rideRequestId;

    showDialog(
      context: context,
      builder: (context) => NotificationDialogBox(
        userRideRequestDetails: userRideRequestDetails,
      ),
    );
  });
}


    Future generateAndGetToken() async {
      String? registrationToken = await messaging.getToken();
      print("FCM registration Token: ${registrationToken}");

      FirebaseDatabase.instance.ref()
      .child("drivers")
      .child(firebaseAuth.currentUser!.uid)
      .child("token")
      .set(registrationToken);

      messaging.subscribeToTopic("allDrivers");
      messaging.subscribeToTopic("allUsers");
    }
}
