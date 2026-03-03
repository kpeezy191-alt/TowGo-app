import 'dart:async';

import 'package:driver_app/models/direction_details_info.dart';
import 'package:driver_app/models/driver_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:driver_app/models/user_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';

FirebaseAuth get firebaseAuth => FirebaseAuth.instance;
User? currentUser;

StreamSubscription<Position>? streamSubscriptionPosition;
StreamSubscription<Position>? streamSubscriptionDriverLivePosition;

final AudioPlayer audioPlayer = AudioPlayer();

UserModel? userModelCurrentInfo;

Position? driverCurrentPosition;

DriverData onlineDriverData = DriverData();

String? driverVehicleType = "";
