class Book {
  final String id;
  final String title;
  final String author;
  bool _isAvailable = true;

  Book(this.id, this.title, this.author);

  bool get isAvailable => _isAvailable;

  void markAsBorrowed() {
    _isAvailable = false;
  }

  void markAsReturned() {
    _isAvailable = true;
  }

  void displayInfo() {
    final status = _isAvailable ? 'Available' : 'Borrowed';
    print('[$id] "$title" by $author — $status');
  }
}

class Member {
  final String id;
  final String name;
  final List<String> _borrowedBookIds = [];

  Member(this.id, this.name);

  List<String> get borrowedBookIds => List.unmodifiable(_borrowedBookIds);

  void addBorrowedBook(String bookId) {
    _borrowedBookIds.add(bookId);
  }

  void removeBorrowedBook(String bookId) {
    _borrowedBookIds.remove(bookId);
  }
}

class BorrowRecord {
  final String bookId;
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  DateTime? returnDate;

  BorrowRecord({
    required this.bookId,
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
  });

  bool isOverdue(DateTime currentDate) {
    if (returnDate != null) {
      return returnDate!.isAfter(dueDate);
    }
    return currentDate.isAfter(dueDate);
  }

  double calculateFine(DateTime currentDate, {double finePerDay = 10.0}) {
    final effectiveDate = returnDate ?? currentDate;
    if (!effectiveDate.isAfter(dueDate)) {
      return 0.0;
    }
    final overdueDays = effectiveDate.difference(dueDate).inDays;
    return overdueDays * finePerDay;
  }
}

class Library {
  final String name;
  final double dailyFineRate;
  final Map<String, Book> _books = {};
  final Map<String, Member> _members = {};
  final List<BorrowRecord> _records = [];

  Library(this.name, {this.dailyFineRate = 10.0});

  void addBook(Book book) {
    if (_books.containsKey(book.id)) {
      print('Error: Book ID ${book.id} already exists.');
      return;
    }
    _books[book.id] = book;
    print('Added book: "${book.title}".');
  }

  void registerMember(Member member) {
    if (_members.containsKey(member.id)) {
      print('Error: Member ID ${member.id} already exists.');
      return;
    }
    _members[member.id] = member;
    print('Registered member: ${member.name}.');
  }

  List<Book> searchBooks(String query) {
    final normalized = query.trim().toLowerCase();
    return _books.values.where((book) {
      return book.title.toLowerCase().contains(normalized) ||
          book.author.toLowerCase().contains(normalized);
    }).toList();
  }

  void borrowBook(
    String memberId,
    String bookId, {
    int loanDays = 7,
    DateTime? borrowDate,
  }) {
    final member = _members[memberId];
    final book = _books[bookId];

    if (member == null) {
      print('Error: Member $memberId not found.');
      return;
    }
    if (book == null) {
      print('Error: Book $bookId not found.');
      return;
    }
    if (!book.isAvailable) {
      print('Error: "${book.title}" is currently unavailable.');
      return;
    }

    final start = borrowDate ?? DateTime.now();
    final due = start.add(Duration(days: loanDays));

    book.markAsBorrowed();
    member.addBorrowedBook(bookId);
    _records.add(
      BorrowRecord(
        bookId: bookId,
        memberId: memberId,
        borrowDate: start,
        dueDate: due,
      ),
    );

    print(
      '${member.name} borrowed "${book.title}". Due on: ${due.toLocal().toString().split(' ')[0]}',
    );
  }

  void returnBook(String memberId, String bookId, {DateTime? returnDate}) {
    final member = _members[memberId];
    final book = _books[bookId];

    if (member == null || book == null) {
      print('Error: Invalid member or book ID.');
      return;
    }

    BorrowRecord? activeRecord;
    for (final record in _records) {
      if (record.bookId == bookId &&
          record.memberId == memberId &&
          record.returnDate == null) {
        activeRecord = record;
        break;
      }
    }

    if (activeRecord == null) {
      print(
        'Error: No active borrowing record found for this book and member.',
      );
      return;
    }

    final actualReturn = returnDate ?? DateTime.now();
    activeRecord.returnDate = actualReturn;
    book.markAsReturned();
    member.removeBorrowedBook(bookId);

    final fine = activeRecord.calculateFine(
      actualReturn,
      finePerDay: dailyFineRate,
    );
    print('${member.name} returned "${book.title}".');
    if (fine > 0) {
      print('Late return fine: $fine EGP.');
    } else {
      print('Returned on time. No fine.');
    }
  }

  void displayOverdueBooks({DateTime? currentDate}) {
    final now = currentDate ?? DateTime.now();
    print('--- Overdue Books ---');
    bool found = false;
    for (final record in _records) {
      if (record.returnDate == null && record.isOverdue(now)) {
        found = true;
        final book = _books[record.bookId];
        final member = _members[record.memberId];
        final fine = record.calculateFine(now, finePerDay: dailyFineRate);
        print(
          'Book: "${book?.title}" | Member: ${member?.name} | Fine so far: $fine EGP',
        );
      }
    }
    if (!found) {
      print('No overdue books.');
    }
  }

  void displayAllBooks() {
    print('--- $name Books ---');
    for (final book in _books.values) {
      book.displayInfo();
    }
  }
}

void main() {
  Library library = Library('City Tech Library', dailyFineRate: 15.0);

  library.addBook(Book('B-01', 'Clean Code', 'Robert C. Martin'));
  library.addBook(Book('B-02', 'Flutter in Action', 'Eric Windmill'));
  library.addBook(Book('B-03', 'Dart Apprentice', 'Jonathan Sande'));

  library.registerMember(Member('M-01', 'Abdelrahman'));
  library.registerMember(Member('M-02', 'Ziad'));

  print('--- Search Results for "dart" ---');
  for (final book in library.searchBooks('dart')) {
    book.displayInfo();
  }

  final pastDate = DateTime.now().subtract(const Duration(days: 10));
  library.borrowBook('M-01', 'B-01', loanDays: 7, borrowDate: pastDate);
  library.borrowBook('M-02', 'B-01');

  library.displayOverdueBooks();

  library.returnBook('M-01', 'B-01');
  library.borrowBook('M-02', 'B-01');

  library.displayAllBooks();
}
