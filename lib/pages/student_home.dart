// ignore_for_file: avoid_print, use_build_context_synchronously

import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  int flag = 0;
  User? user = FirebaseAuth.instance.currentUser;
  late final String currEmail = user?.email.toString() ?? "null";

  String semesterChoosen = "Select an Option";
  String subjectChoosen = "Select an Option";
  String slotChoosen = "Select an Option";
  String attendanceType = "Practical"; // Default to Practical
  String registeredSemester = "";
  String registeredSlot = "";

  final Strategy strategy = Strategy.P2P_STAR;
  Map<String, ConnectionInfo> endpointMap = {};

  // List of items in our dropdown menu
  var semester = ["Select an Option", "1", "2", "3", "4", "5", "6"];
  var subject = ["Select an Option", "OOPS", "DBMS", "CN", "OS"];
  var slot = ["Select an Option", "A", "B"];
  var attendanceTypes = ["Lecture", "Practical"];

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _fetchStudentDetails();
  }

  void _requestPermissions() async {
    await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
    ].request();
  }

  void _fetchStudentDetails() async {
    try {
      // Fetch all student documents and find the one containing the current email
      QuerySnapshot studentQuery =
          await FirebaseFirestore.instance.collection("Student").get();

      for (var doc in studentQuery.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        List<dynamic> studentList = data['Students'] ?? [];
        bool found = false;
        for (var student in studentList) {
          if (student is Map<String, dynamic> &&
              student['Email'] == currEmail) {
            found = true;
            break;
          }
        }
        if (found) {
          String docId = doc.id; // e.g., "Semester 3 Slot A"
          List<String> parts = docId.split(" ");
          if (parts.length >= 4) {
            registeredSemester = parts[1]; // "3"
            registeredSlot = parts[3]; // "A"
            semesterChoosen = registeredSemester;
            slotChoosen = registeredSlot;
            setState(() {});
          }
          break; // Found the student, no need to check further
        }
      }
    } catch (e) {
      print("Error fetching student details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        setState(() {
          flag = 0;
        });
        // Allow the app to be closed
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Student HomePage"),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Get.offNamed('/login');
              },
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (flag == 0)
                    Column(
                      children: [
                        //Display Registered Semester (No Selection)
                        Container(
                          margin: EdgeInsets.symmetric(
                              vertical:
                                  MediaQuery.of(context).size.height * 0.02,
                              horizontal:
                                  MediaQuery.of(context).size.height * 0.01),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Semester: ",
                                  style: TextStyle(fontSize: 13)),
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  registeredSemester.isNotEmpty
                                      ? registeredSemester
                                      : "Loading...",
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        //Select Subject
                        Container(
                          margin: EdgeInsets.symmetric(
                              vertical:
                                  MediaQuery.of(context).size.height * 0.02,
                              horizontal:
                                  MediaQuery.of(context).size.height * 0.01),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Choose Subject',
                                  style: TextStyle(fontSize: 13)),
                              DropdownButton(
                                value: subjectChoosen, // Initial Value
                                icon: const Icon(Icons
                                    .keyboard_arrow_down), // Down Arrow Icon
                                items: subject.map((String items) {
                                  return DropdownMenuItem(
                                    value: items,
                                    child: Text(items),
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  setState(() {
                                    subjectChoosen = newValue!;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        //Select Attendance Type
                        Container(
                          margin: EdgeInsets.symmetric(
                              vertical:
                                  MediaQuery.of(context).size.height * 0.02,
                              horizontal:
                                  MediaQuery.of(context).size.height * 0.01),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Attendance Type',
                                  style: TextStyle(fontSize: 13)),
                              DropdownButton(
                                value: attendanceType,
                                icon: const Icon(Icons.keyboard_arrow_down),
                                items: attendanceTypes.map((String items) {
                                  return DropdownMenuItem(
                                    value: items,
                                    child: Text(items),
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  setState(() {
                                    attendanceType = newValue!;
                                    // Reset slot if Lecture is selected
                                    if (attendanceType == "Lecture") {
                                      slotChoosen = "All";
                                    } else {
                                      slotChoosen = registeredSlot;
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        //Display Registered Slot (Only for Practical)
                        if (attendanceType == "Practical")
                          Container(
                            margin: EdgeInsets.symmetric(
                                vertical:
                                    MediaQuery.of(context).size.height * 0.02,
                                horizontal:
                                    MediaQuery.of(context).size.height * 0.01),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('Slot: ',
                                    style: TextStyle(fontSize: 13)),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(
                                    registeredSlot.isNotEmpty
                                        ? registeredSlot
                                        : "Loading...",
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: endPointFoundHandler,
                          child: Container(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Column(
                                    children: [
                                      Container(
                                          padding: const EdgeInsets.all(20),
                                          margin: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            border:
                                                Border.all(color: Colors.grey),
                                            borderRadius:
                                                BorderRadius.circular(72),
                                          ),
                                          child: const Icon(Icons.check_circle,
                                              size: 84)),
                                    ],
                                  ),
                                  const Text(
                                    "Tap to mark attendance",
                                    style: TextStyle(
                                      fontSize: 20,
                                    ),
                                  )
                                ],
                              )),
                        ),
                      ],
                    ),
                  if (flag == 1)
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          print("Ripple Animation");
                          setState(() {
                            flag = 0;
                          });
                        },
                        child: const Text("Cancel"),
                      ),
                    ),
                  if (flag == 2)
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 84, color: Colors.green),
                          const SizedBox(height: 10),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text("Attendance recorded!",
                                  style: TextStyle(fontSize: 20)),
                            ],
                          ),
                          const SizedBox(height: 30),
                          TextButton(
                              onPressed: () {
                                setState(() {
                                  flag = 0;
                                });
                              },
                              child: const Text("Back")),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void endPointFoundHandler() async {
    if (semesterChoosen == "Select an Option" ||
        subjectChoosen == "Select an Option" ||
        (attendanceType == "Practical" && slotChoosen == "Select an Option")) {
      showSnackbar("Please select all fields");
      return;
    }

    setState(() {
      flag = 1;
    });

    try {
      DateTime now = DateTime.now();
      String formattedDate =
          '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

      String effectiveSlot = attendanceType == "Lecture" ? "All" : slotChoosen;

      // Check if attendance is started by teacher for the selected subject
      var attendanceDoc = await FirebaseFirestore.instance
          .collection("Attendance")
          .doc(
              "${formattedDate}_${semesterChoosen}_${subjectChoosen}_${effectiveSlot}")
          .get();
      if (!attendanceDoc.exists ||
          !(attendanceDoc.data()?['attendanceStarted'] ?? false)) {
        showSnackbar("Attendance not started by teacher for this subject yet");
        setState(() {
          flag = 0;
        });
        return;
      }

      // Demo mode: Directly save attendance to Firestore without Bluetooth
      await FirebaseFirestore.instance
          .collection("Attendance")
          .doc(
              "${formattedDate}_${semesterChoosen}_${subjectChoosen}_${effectiveSlot}")
          .update({
        "present": FieldValue.arrayUnion([currEmail])
      });

      // Also update the daily collection as in original
      var db = FirebaseFirestore.instance
          .collection(formattedDate)
          .doc("$semesterChoosen Slot $effectiveSlot");
      var data = await db.get();
      if (!data.exists) {
        await db.set({
          '$subjectChoosen': FieldValue.arrayUnion([currEmail]),
        });
      } else {
        await db.update({
          '$subjectChoosen': FieldValue.arrayUnion([currEmail]),
        });
      }

      showSnackbar("Attendance saved in Firestore (Demo Mode)");
      setState(() {
        flag = 2;
      });
    } catch (e) {
      print("Error: $e");
      setState(() {
        flag = 0;
      });
      showSnackbar("Error: $e");
    }
  }

  void onConnectionInit(String id, ConnectionInfo info) {
    showModalBottomSheet(
      context: context,
      builder: (builder) {
        return Center(
          child: Column(
            children: <Widget>[
              Text("id: $id"),
              Text("Token: ${info.authenticationToken}"),
              Text("Name: ${info.endpointName}"),
              Text("Incoming: ${info.isIncomingConnection}"),
              ElevatedButton(
                child: const Text("Accept Connection"),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    endpointMap[id] = info;
                  });
                  Nearby().acceptConnection(
                    id,
                    onPayLoadRecieved: (endid, payload) async {},
                    onPayloadTransferUpdate: (endid, payloadTransferUpdate) {},
                  );
                },
              ),
              ElevatedButton(
                child: const Text("Reject Connection"),
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await Nearby().rejectConnection(id);
                  } catch (e) {
                    showSnackbar(e);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void showSnackbar(dynamic a) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(a.toString()),
    ));
  }
}
