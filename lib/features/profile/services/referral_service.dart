class ReferralService {
  static const String referralCode = 'U45-GUEST-FREE';

  static int friendsInvited = 3;
  static int passesClaimed = 2;
  static int bonusDaysEarned = 14;

  static String get shareMessage {
    return 'Join me at Unit 45 Gym! Use my guest pass code $referralCode to get a FREE 1-Day All-Access Pass with InBody scan.\n\nClaim now: https://unit45gym.com/pass?code=$referralCode';
  }
}
