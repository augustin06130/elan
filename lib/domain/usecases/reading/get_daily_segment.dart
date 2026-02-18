import '../../entities/segment.dart';
import '../../entities/user.dart';
import '../../repositories/reading_repository.dart';

class GetDailySegment {
  final ReadingRepository _readingRepository;

  GetDailySegment(this._readingRepository);

  Future<Segment> call(AppUser user) async {
    if (user.isPremium && user.currentBookId != null) {
      return _readingRepository.getSegmentByIndex(
        user.currentBookId!,
        user.currentSegmentIndex,
      );
    }
    return _readingRepository.getRandomSegment();
  }
}
