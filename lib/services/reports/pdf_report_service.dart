import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/buying_recommendation.dart';
import '../../models/checklist_item.dart';
import '../../models/damage_observation.dart';
import '../../models/inspection_record.dart';
import '../engines/buying_recommendation_engine.dart';
import '../engines/health_score_engine.dart';
import '../engines/repair_cost_estimator.dart';

abstract interface class PdfReportService {
  Future<List<int>> buildReportBytes(InspectionRecord record);
  String buildPlainTextSummary(InspectionRecord record);
}

/// Pure-Dart PDF 1.4 report builder producing valid multi-line PDF bytes
/// containing BuyRight Auto branding, vehicle details, findings, score, and verdict.
class LocalPdfReportService implements PdfReportService {
  const LocalPdfReportService();

  @override
  String buildPlainTextSummary(InspectionRecord record) {
    final score = const HealthScoreEngine().calculateForRecord(record);
    final estimate = const RepairCostEstimator().estimateForRecord(record);
    final rec = const BuyingRecommendationEngine().evaluate(
      score,
      estimate: estimate,
      askingPrice: record.vehicle?.askingPrice,
    );
    final verdictLabel = switch (rec.verdict) {
      RecommendationVerdict.recommended => 'RECOMMENDED',
      RecommendationVerdict.buyOnlyAfterRepairs => 'BUY ONLY AFTER REPAIRS',
      RecommendationVerdict.avoidBuying => 'AVOID BUYING',
    };

    final lines = <String>[
      '${AppConstants.brandName} - Vehicle Inspection Report',
      'Generated: ${Formatters.formatDateIst(DateTime.now())}',
      'Vehicle: ${record.vehicleLabel}',
      if (record.vehicle != null) ...[
        'Reg No: ${record.vehicle!.regNumber} | VIN: ${record.vehicle!.vin.isEmpty ? "N/A" : record.vehicle!.vin}',
        'Fuel/Trans: ${record.vehicle!.fuelType} / ${record.vehicle!.transmission} | Odometer: ${Formatters.formatKm(record.vehicle!.odometerKm)}',
        'Seller: ${record.vehicle!.sellerName} (${record.vehicle!.sellerPhone})',
        'Asking Price: ${Formatters.formatCurrency(record.vehicle!.askingPrice)}',
      ],
      '------------------------------------------------------------',
      'Health Score: ${score.overallScore}/100 (Risk: ${score.riskLevel.name.toUpperCase()})',
      'Incomplete/Unverified Items: ${score.missingItemCount} (NOT counted as passed)',
      'Buying Verdict: $verdictLabel',
      'Estimated Repair Range: ${Formatters.formatCurrency(estimate.minCost)} - ${Formatters.formatCurrency(estimate.maxCost)}',
      '------------------------------------------------------------',
      'Category Scores:',
      for (final entry in score.categoryScores.entries)
        '  - ${entry.key}: ${entry.value}/100',
      '------------------------------------------------------------',
      'Flagged Checklist Issues:',
      ...() {
        final flagged = record.checklistItems
            .where((i) => i.rating == ItemRating.damaged || i.rating == ItemRating.needsAttention)
            .toList();
        if (flagged.isEmpty) return ['  - None recorded'];
        return flagged.map((i) {
          final status = i.rating == ItemRating.damaged ? 'Damaged' : 'Needs Attention';
          final note = i.notes.isEmpty ? '' : ' (${i.notes})';
          return '  - [${i.category.name}] ${i.label}: $status$note';
        }).toList();
      }(),
      '------------------------------------------------------------',
      'Damage Observations:',
      ...() {
        if (record.damageObservations.isEmpty) return ['  - None logged'];
        return record.damageObservations.map((o) {
          final tag = o.source == ObservationSource.aiObservation
              ? 'AI Observation'
              : 'Confirmed';
          return '  - [$tag / ${o.severity}] ${o.label}';
        }).toList();
      }(),
      '------------------------------------------------------------',
      'Disclaimers:',
      '  * ${AppConstants.hiddenDamageDisclaimer}',
      '  * ${AppConstants.repairCostDisclaimer}',
      '  * ${AppConstants.officialVerificationUnavailable}',
    ];

    return lines.join('\n');
  }

  @override
  Future<List<int>> buildReportBytes(InspectionRecord record) async {
    final text = buildPlainTextSummary(record);
    final rawLines = text.split('\n');
    final wrappedLines = <String>[];
    for (final line in rawLines) {
      wrappedLines.addAll(_wrapLine(line, 86));
    }

    final contentBuffer = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 10 Tf')
      ..writeln('42 758 Td')
      ..writeln('13 TL');
    final maxLines = wrappedLines.length > 54 ? 54 : wrappedLines.length;
    for (var i = 0; i < maxLines; i++) {
      final escaped = _escapePdfString(wrappedLines[i]);
      if (i == 0) {
        contentBuffer.writeln('($escaped) Tj');
      } else {
        contentBuffer.writeln('T* ($escaped) Tj');
      }
    }
    if (wrappedLines.length > maxLines) {
      contentBuffer.writeln('T* (... additional lines available in full summary ...) Tj');
    }
    contentBuffer.writeln('ET');

    final streamBytes = latin1.encode(contentBuffer.toString());

    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>\nendobj\n',
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      '5 0 obj\n<< /Length ${streamBytes.length} >>\nstream\n${contentBuffer}endstream\nendobj\n',
    ];

    final out = StringBuffer()..write('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(out.length);
      out.write(obj);
    }

    final xrefStart = out.length;
    out
      ..writeln('xref')
      ..writeln('0 ${objects.length + 1}')
      ..writeln('0000000000 65535 f ');
    for (var i = 1; i < offsets.length; i++) {
      out.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    out
      ..writeln('trailer')
      ..writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>')
      ..writeln('startxref')
      ..writeln('$xrefStart')
      ..writeln('%%EOF');

    return latin1.encode(out.toString());
  }

  static List<String> _wrapLine(String line, int width) {
    if (line.length <= width) return [line];
    final result = <String>[];
    var start = 0;
    while (start < line.length) {
      final end = (start + width < line.length) ? start + width : line.length;
      result.add(line.substring(start, end));
      start = end;
    }
    return result;
  }

  static String _escapePdfString(String input) {
    final ascii = input.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
    return ascii
        .replaceAll('\\', '\\\\')
        .replaceAll('(', '\\(')
        .replaceAll(')', '\\)');
  }
}
