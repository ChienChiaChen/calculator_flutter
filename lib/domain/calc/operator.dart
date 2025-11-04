/// Calculator operators
enum Operator {
  add,
  subtract,
  multiply,
  divide;

  String get symbol {
    switch (this) {
      case Operator.add:
        return '+';
      case Operator.subtract:
        return '−';
      case Operator.multiply:
        return '×';
      case Operator.divide:
        return '÷';
    }
  }

  String get semanticLabel {
    switch (this) {
      case Operator.add:
        return 'Add';
      case Operator.subtract:
        return 'Subtract';
      case Operator.multiply:
        return 'Multiply';
      case Operator.divide:
        return 'Divide';
    }
  }
}