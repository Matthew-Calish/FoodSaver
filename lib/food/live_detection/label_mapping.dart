/// Mapowanie klas modelu (z labels.txt) na nazwy produktów w aplikacji
/// (takie, jakie widzi FoodPreset.match / lista podpowiedzi).
///
/// UZUPEŁNIJ pod swój dataset. Jeśli klasa nie jest tu wpisana, używana jest
/// oryginalna etykieta z modelu.
const Map<String, String> kModelLabelToFoodName = {
  // 'apple': 'jabłko',
  // 'banana': 'banan',
  // 'milk': 'mleko',
};

String mapLabelToName(String label) => kModelLabelToFoodName[label] ?? label;
