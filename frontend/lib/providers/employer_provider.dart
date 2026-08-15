import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/employer_repository.dart';

final employerRepositoryProvider = Provider((ref) => EmployerRepository());
