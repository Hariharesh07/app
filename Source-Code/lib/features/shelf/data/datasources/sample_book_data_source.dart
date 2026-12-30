import '../../domain/entities/book.dart';

class SampleBookDataSource {
  Future<List<Book>> fetchBooks() async {
    return const [
      Book(
        id: 'atomic-habits',
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Personal Growth',
        coverColorValue: 0xFFE9B44C,
        progress: 0.68,
      ),
      Book(
        id: 'educated',
        title: 'Educated',
        author: 'Tara Westover',
        category: 'Memoir',
        coverColorValue: 0xFF779A8C,
      ),
      Book(
        id: 'design-everyday',
        title: 'The Design of Everyday Things',
        author: 'Don Norman',
        category: 'Design',
        coverColorValue: 0xFFC47B61,
        progress: 0.32,
      ),
      Book(
        id: 'tomorrow',
        title: 'Tomorrow, and Tomorrow, and Tomorrow',
        author: 'Gabrielle Zevin',
        category: 'Fiction',
        coverColorValue: 0xFF6D82AA,
      ),
      Book(
        id: 'silent-patient',
        title: 'The Silent Patient',
        author: 'Alex Michaelides',
        category: 'Mystery',
        coverColorValue: 0xFF73648D,
      ),
      Book(
        id: 'small-things',
        title: 'Small Things Like These',
        author: 'Claire Keegan',
        category: 'Fiction',
        coverColorValue: 0xFFB36D69,
      ),
    ];
  }
}
