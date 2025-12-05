import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late GoogleMapController _googleMapController;

  Position? initialCurrentLocation;
  Set<Marker> _currentLocationMarker = {};
  Position? _currentLocation;
  List<LatLng> _polyLinePointsSet = [];

  @override
  void initState() {
    _initialCurrentLocation();
    _updateCurrentLocation();
    super.initState();
  }

  Future<void> _initialCurrentLocation() async {
    _handleLocationPermission(() async {
      Position position = await Geolocator.getCurrentPosition();
      initialCurrentLocation = position;
      _googleMapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              initialCurrentLocation!.latitude,
              initialCurrentLocation!.longitude,
            ),
            zoom: 16,
          ),
        ),
      );
      _currentLocationMarker = {
        Marker(
          markerId: MarkerId('initialCurrentLocation'),
          position: LatLng(
            initialCurrentLocation!.latitude,
            initialCurrentLocation!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          onTap: () {
          },
          infoWindow: InfoWindow(
            title: 'Initial Current Location:',
            snippet: '${initialCurrentLocation!
                .latitude}, ${initialCurrentLocation!.longitude}',
          ),

        )
      };
      _polyLinePointsSet.add(LatLng(
        initialCurrentLocation!.latitude,
        initialCurrentLocation!.longitude,
      ));
      setState(() {});
    });
  }

  // Use Future.Delayed for every 10 second otherwise i can use getPositionStream
  // Future.Delayed -> another option Timer
  // i used two marker 1) for initial current location and 2) dynamic current location

  Future<void> _updateCurrentLocation() async {

    _handleLocationPermission(() async {
      Position position = await Geolocator.getCurrentPosition();
      _currentLocation = position;
      _googleMapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              _currentLocation!.latitude,
              _currentLocation!.longitude,
            ),
            zoom: 16,
          ),
        ),
      );
      _currentLocationMarker = {
        Marker(
          markerId: MarkerId('initialCurrentLocation'),
          position: LatLng(
            initialCurrentLocation!.latitude,
            initialCurrentLocation!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          onTap: () {
          },
          infoWindow: InfoWindow(
            title: 'Initial Current Location:',
            snippet: '${initialCurrentLocation!
                .latitude}, ${initialCurrentLocation!.longitude}',
          ),

        ),
        Marker(
          markerId: MarkerId('currentLocation'),
          position: LatLng(
            _currentLocation!.latitude,
            _currentLocation!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          onTap: () {
          },
          infoWindow: InfoWindow(
            title: 'My Current Location:',
            snippet: '${_currentLocation!
                .latitude}, ${_currentLocation!.longitude}',
          ),

        )
      };
      _polyLinePointsSet.add(LatLng(
        position.latitude,
        position.longitude,
      ));

      setState(() {});
    });

    Future.delayed(Duration(seconds: 10), _updateCurrentLocation);
  }

  Future<void> _handleLocationPermission(VoidCallback onSuccess) async {
    // check permission status
    LocationPermission permissionStatus = await Geolocator.checkPermission();

    if (_isPermissionInGranted(permissionStatus)) {
      //permission available
      //check gps location enabled ?
      bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (isServiceEnabled) {
        // service enabled
        onSuccess();
      } else {
        // service disable
        // request to enable gps service
        Geolocator.openLocationSettings();
      }
    } else {
      //doesn't permission
      // need to request location permission
      LocationPermission permission = await Geolocator.requestPermission();
      if (_isPermissionInGranted(permission)) {
        _initialCurrentLocation();
      }
    }
  }

  bool _isPermissionInGranted(LocationPermission locationPermission) {
    return locationPermission == LocationPermission.always ||
        locationPermission == LocationPermission.whileInUse;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Google Map')),
      body: GoogleMap(
        mapType: MapType.normal,
        myLocationEnabled: false,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        zoomGesturesEnabled: true,
        trafficEnabled: true,
        initialCameraPosition: CameraPosition(
            zoom: 16,
            target: LatLng(23.669612175789684, 90.56469719856977)
        ),
        onMapCreated: (GoogleMapController controller) {
          _googleMapController = controller;
        },
        markers: _currentLocationMarker,

        polylines: <Polyline>{
          Polyline(
            polylineId: PolylineId('home_to_office'),
            points: _polyLinePointsSet,
            color: Colors.purple,
            width: 4,
            startCap: Cap.roundCap,
            endCap: Cap.buttCap,
          ),
        },

      ),
    );
  }
}
