import 'dart:io';



class ItineraryPackageModel {
  final int PackageId;
  final List<int> Day;
  final List<String> DayHeading;
  final List<String> DayDescription;
  final List<File> ItineraryImage;
  final Map<int, List<int>>? RemovedImageIndices; // Map<dayIndex, List<imageIndex>>

  ItineraryPackageModel({
    required this.PackageId, 
    required this.Day, 
    required this.DayHeading, 
    required this.DayDescription, 
    required this.ItineraryImage,
    this.RemovedImageIndices,
  });
  Map<String, dynamic> toJson() {
    return{
      'PackageId': PackageId,
      'Day': Day,
      'DayHeading': DayHeading,
      'DayDescription': DayDescription,
      'ItineraryImage': ItineraryImage,
      'RemovedImageIndices': RemovedImageIndices,
    };

  }

}