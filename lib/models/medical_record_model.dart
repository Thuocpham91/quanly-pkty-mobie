import 'dart:convert';

class ClinicalSigns {
  String temperature;
  String weight;
  String dewormed;
  String bloodPressure;
  String spo2;
  String vaccinated;
  String heartRate;
  String pulse;
  String clinicalManifestation;

  ClinicalSigns({
    this.temperature = '',
    this.weight = '',
    this.dewormed = '',
    this.bloodPressure = '',
    this.spo2 = '',
    this.vaccinated = '',
    this.heartRate = '',
    this.pulse = '',
    this.clinicalManifestation = '',
  });

  factory ClinicalSigns.fromJson(Map<String, dynamic> json) {
    return ClinicalSigns(
      temperature: json['temperature']?.toString() ?? '',
      weight: json['weight']?.toString() ?? '',
      dewormed: json['dewormed']?.toString() ?? '',
      bloodPressure: json['bloodPressure']?.toString() ?? '',
      spo2: json['spo2']?.toString() ?? '',
      vaccinated: json['vaccinated']?.toString() ?? '',
      heartRate: json['heartRate']?.toString() ?? '',
      pulse: json['pulse']?.toString() ?? '',
      clinicalManifestation: json['clinicalManifestation']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'weight': weight,
      'dewormed': dewormed,
      'bloodPressure': bloodPressure,
      'spo2': spo2,
      'vaccinated': vaccinated,
      'heartRate': heartRate,
      'pulse': pulse,
      'clinicalManifestation': clinicalManifestation,
    };
  }
}

class ExaminationPackage {
  String inpatientTreatment;
  String medicineSales;
  String liquidMedicine;

  ExaminationPackage({
    this.inpatientTreatment = '',
    this.medicineSales = '',
    this.liquidMedicine = '',
  });

  factory ExaminationPackage.fromJson(Map<String, dynamic> json) {
    return ExaminationPackage(
      inpatientTreatment: json['inpatientTreatment']?.toString() ?? '',
      medicineSales: json['medicineSales']?.toString() ?? '',
      liquidMedicine: json['liquidMedicine']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inpatientTreatment': inpatientTreatment,
      'medicineSales': medicineSales,
      'liquidMedicine': liquidMedicine,
    };
  }
}

class PrescriptionItem {
  String name;
  int qty;
  String unit;
  String dosage;
  String usage;
  String note;

  PrescriptionItem({
    required this.name,
    this.qty = 1,
    this.unit = 'Viên',
    this.dosage = '',
    this.usage = '',
    this.note = '',
  });

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionItem(
      name: json['name']?.toString() ?? '',
      qty: int.tryParse(json['qty']?.toString() ?? '1') ?? 1,
      unit: json['unit']?.toString() ?? 'Viên',
      dosage: json['dosage']?.toString() ?? '',
      usage: json['usage']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'qty': qty,
      'unit': unit,
      'dosage': dosage,
      'usage': usage,
      'note': note,
    };
  }
}

class ServiceItem {
  String name;
  int qty;
  double price;
  double total;
  String note;

  ServiceItem({
    required this.name,
    this.qty = 1,
    this.price = 0.0,
    this.total = 0.0,
    this.note = '',
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    final qtyVal = int.tryParse(json['qty']?.toString() ?? '1') ?? 1;
    final priceVal = double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;
    return ServiceItem(
      name: json['name']?.toString() ?? '',
      qty: qtyVal,
      price: priceVal,
      total: double.tryParse(json['total']?.toString() ?? '') ?? (qtyVal * priceVal),
      note: json['note']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'qty': qty,
      'price': price,
      'total': total,
      'note': note,
    };
  }
}

class RecordSummary {
  String diagnosis;
  String prognosis;
  String advice;
  String followUp;
  String followUpReason;
  String note;

  RecordSummary({
    this.diagnosis = '',
    this.prognosis = '',
    this.advice = '',
    this.followUp = '',
    this.followUpReason = '',
    this.note = '',
  });

  factory RecordSummary.fromJson(Map<String, dynamic> json) {
    return RecordSummary(
      diagnosis: json['diagnosis']?.toString() ?? '',
      prognosis: json['prognosis']?.toString() ?? '',
      advice: json['advice']?.toString() ?? '',
      followUp: json['followUp']?.toString() ?? '',
      followUpReason: json['followUpReason']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diagnosis': diagnosis,
      'prognosis': prognosis,
      'advice': advice,
      'followUp': followUp,
      'followUpReason': followUpReason,
      'note': note,
    };
  }
}

class MedicalExamRecord {
  final String id;
  String date;
  String branch;
  String vetName;
  String customerSymptoms;
  ClinicalSigns clinicalSigns;
  ExaminationPackage examinationPackage;
  List<PrescriptionItem> prescriptions;
  List<ServiceItem> services;
  RecordSummary? summary;

  MedicalExamRecord({
    required this.id,
    required this.date,
    this.branch = '',
    this.vetName = '',
    this.customerSymptoms = '',
    required this.clinicalSigns,
    required this.examinationPackage,
    required this.prescriptions,
    required this.services,
    this.summary,
  });

  factory MedicalExamRecord.fromJson(Map<String, dynamic> json) {
    var presList = json['prescriptions'] as List? ?? [];
    var svList = json['services'] as List? ?? [];

    return MedicalExamRecord(
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      branch: json['branch'] ?? '',
      vetName: json['vetName'] ?? '',
      customerSymptoms: json['customerSymptoms'] ?? '',
      clinicalSigns: json['clinicalSigns'] != null
          ? ClinicalSigns.fromJson(json['clinicalSigns'])
          : ClinicalSigns(),
      examinationPackage: json['examinationPackage'] != null
          ? ExaminationPackage.fromJson(json['examinationPackage'])
          : ExaminationPackage(),
      prescriptions: presList.map((e) => PrescriptionItem.fromJson(e)).toList(),
      services: svList.map((e) => ServiceItem.fromJson(e)).toList(),
      summary: json['summary'] != null ? RecordSummary.fromJson(json['summary']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'branch': branch,
      'vetName': vetName,
      'customerSymptoms': customerSymptoms,
      'clinicalSigns': clinicalSigns.toJson(),
      'examinationPackage': examinationPackage.toJson(),
      'prescriptions': prescriptions.map((e) => e.toJson()).toList(),
      'services': services.map((e) => e.toJson()).toList(),
      'summary': summary?.toJson(),
    };
  }

  /// Parses multiple medical records from a serialized notes string
  static List<MedicalExamRecord> parseFromNotes(String? notes, {String fallbackDate = '', String fallbackWeight = '', String fallbackNotes = ''}) {
    if (notes == null || notes.isEmpty) return [];
    try {
      final decoded = jsonDecode(notes);
      if (decoded is Map<String, dynamic> && decoded['medicalRecords'] is List) {
        final recordsList = decoded['medicalRecords'] as List;
        return recordsList.map((e) => MedicalExamRecord.fromJson(e)).toList();
      }
    } catch (e) {
      // If parsing fails, treat it as a legacy text note
      return [
        MedicalExamRecord(
          id: 'legacy',
          date: fallbackDate.isNotEmpty ? fallbackDate.split('T')[0] : DateTime.now().toString().split(' ')[0],
          branch: 'Bệnh viện thú y pet 24h- Cầu Giấy',
          vetName: 'Bs Nghi',
          customerSymptoms: 'Bệnh lý cũ',
          clinicalSigns: ClinicalSigns(
            weight: fallbackWeight,
            clinicalManifestation: notes,
          ),
          examinationPackage: ExaminationPackage(),
          prescriptions: [],
          services: [],
          summary: RecordSummary(note: notes),
        )
      ];
    }
    return [];
  }

  /// Encodes a list of medical records into a notes string format
  static String serializeToNotes(List<MedicalExamRecord> records) {
    return jsonEncode({
      'medicalRecords': records.map((e) => e.toJson()).toList(),
    });
  }
}
