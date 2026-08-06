/// UseCase: Kontrak abstrak dasar untuk seluruh UseCases di Domain Layer
abstract class UseCase<T, Params> {
  Future<T> call(Params params);
}

class NoParams {}
