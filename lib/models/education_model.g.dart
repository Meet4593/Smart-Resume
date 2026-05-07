// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EducationModelAdapter extends TypeAdapter<EducationModel> {
  @override
  final int typeId = 1;

  @override
  EducationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationModel(
      college: fields[0] as String,
      degree: fields[1] as String,
      cgpa: fields[2] as String,
      startYear: fields[3] as String,
      endYear: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, EducationModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.college)
      ..writeByte(1)
      ..write(obj.degree)
      ..writeByte(2)
      ..write(obj.cgpa)
      ..writeByte(3)
      ..write(obj.startYear)
      ..writeByte(4)
      ..write(obj.endYear);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
