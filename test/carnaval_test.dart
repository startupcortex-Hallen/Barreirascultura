import 'package:barreiras_cultura/core/config/carnaval_config.dart';
import 'package:barreiras_cultura/data/carnaval_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('atalho do Carnaval fica visivel apenas na janela da festa', () {
    expect(CarnavalConfig.homeVisibleAt(DateTime(2026, 12, 10)), isTrue);
    expect(CarnavalConfig.homeVisibleAt(DateTime(2027, 2, 5)), isTrue);
    expect(CarnavalConfig.homeVisibleAt(DateTime(2027, 2, 11)), isFalse);
    expect(CarnavalConfig.homeVisibleAt(DateTime(2027, 3, 1)), isFalse);
  });

  test('contagem do Carnaval usa a abertura de 5 de fevereiro', () {
    expect(
      CarnavalConfig.countdownLabel(DateTime(2026, 12, 10)),
      'Faltam 57 dias',
    );
    expect(
      CarnavalConfig.countdownLabel(DateTime(2027, 1, 1)),
      'Faltam 35 dias',
    );
    expect(CarnavalConfig.countdownLabel(DateTime(2027, 2, 5, 10)), 'É agora!');
    expect(
      CarnavalConfig.countdownLabel(DateTime(2027, 2, 11)),
      'Edição encerrada',
    );
  });

  test('programacao cobre os dias 5 a 10 com atracoes', () {
    expect(carnavalDays.length, 6);
    expect(carnavalDays.first.day, 5);
    expect(carnavalDays.last.day, 10);
    for (final day in carnavalDays) {
      expect(day.events, isNotEmpty);
    }
    expect(
      carnavalBlocks.any((block) => block.name == 'Bloco da Rôla'),
      isTrue,
    );
    expect(carnavalPhotos.length, greaterThanOrEqualTo(5));
    expect(carnavalPolos.length, greaterThanOrEqualTo(3));
  });
}
