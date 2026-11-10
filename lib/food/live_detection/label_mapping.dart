/// Mapowanie klas modelu (z labels.txt) na nazwy produktów w aplikacji
/// (takie, jakie widzi FoodPreset.match / lista podpowiedzi).
///
/// Jeżeli się okaże, że te dwa systemy będą spójne, to można wywalić to mapowanie
const Map<String, String> kModelLabelToFoodName = {
  'apple': 'apple',
  'banana': 'banana',
  'milk': 'milk',
};

String mapLabelToName(String label) => kModelLabelToFoodName[label] ?? label;
