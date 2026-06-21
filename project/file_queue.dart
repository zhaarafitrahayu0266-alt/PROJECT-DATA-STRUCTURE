class Queue<T> {
  List<T?> _elements = [];
  int _front = -1;
  int _rear = -1;
  int _maxQueue = 0;

  Queue(int max) {
    _front = -1;
    _rear = -1;
    _elements = List<T?>.filled(max, null);
    _maxQueue = max;
  }

  int get length {
    if (isEmpty()) return 0;
    return _rear - _front + 1;
  }

  bool isEmpty() {
    return _front == -1 || _front > _rear;
  }

  bool isFull() {
    return _rear == _maxQueue - 1;
  }

  void enqueue(T data) {
    if (isFull()) {
      print("Queue Overflow, tidak dapat mengisi data lagi!");
    } else {
      if (_front == -1) _front = 0; 
      _rear += 1;
      _elements[_rear] = data;
    }
  }

  T? dequeue() {
    if (isEmpty()) {
      print("Queue Underflow, antrean kosong!");
      return null;
    } else {
      T? data = _elements[_front];
      _elements[_front] = null; 
      _front += 1;
      
      if (_front > _rear) {
        _front = -1;
        _rear = -1;
      }
      return data;
    }
  }

  T? peek() {
    if (isEmpty()) return null;
    return _elements[_front];
  }

  List<T> toList() {
    List<T> daftarAktif = [];
    if (!isEmpty()) {
      for (int i = _front; i <= _rear; i++) {
        if (_elements[i] != null) {
          daftarAktif.add(_elements[i]!);
        }
      }
    }
    return daftarAktif;
  }
}