import 'dart:developer';
import 'package:googleapis_auth/auth_io.dart';

class NotificationAccessToken {
  static String? _token;
  // to generate token only once for an app run
  static Future<String?> get getToken async =>
      _token ?? await _getAccessToken();
  // to get admin bearer token
  static Future<String?> _getAccessToken() async {
    try {
      const fMessagingScope =
          'https://www.googleapis.com/auth/firebase.messaging';
      final client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson({
          "type": "service_account",
          "project_id": "wechat-1316d",
          "private_key_id": "4a2400a3baa1e124c2e53d72293ddefbaca443d4",
          "private_key":
              "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDplSYhSPqA37V0\npH3P0hSbhEeETUjmYsBbI0l3xK0DKTkavhx4LpZg17dYPRnvj8W4uPqnIPLd1TLZ\npdJtx4Mgzg42Q82hwqcYkbiSrZ6gvVK/L7cdR85egSg1WKWdau8gZiTT+7bwrFX0\nGkg51YwDa/wWWznWSroSXwds/LMaI59cE4rSq8F38mMXpTTYtKSIQgZLm/FBgvWG\nelg6ZgS9v2BNVrvGj0cnfYZeeJ7Zdi5Sgy7q+i7eL5vwjV126yM2hUt3ctv3ZoA9\nvXFs6fGfspcpD7aui3b9klG5NFwDCw7sROMu8QmI5AW7DGYFYxuYBdeon/+UL18U\nyQl3Y2oHAgMBAAECggEAApjGW7OoeCQq8Uays4ndM46a5pdzIpyqaN9fQWuRDiW6\nEzV6dG67A5+L6cm3psv+JFDqBve2kBDPdn8zDZbIeSQiNwdIMwaIsSueW2lhX6NE\nyIgrQNpZ+0Ef9cf6z7WepK+4/YUfQUojeF/Ip4RJZy6trMHlIdcM+m5OkXD4b+dZ\nU+TteoHKPxWtnJMUBrGhtMgiLdit68jHDfiaRJm167YcRPkvNaMdJaecHKMP7Pfe\noZXf5qIw38t70MTrln8ahBIMwJ4ChzOIWzMxyz72NSxm9GnLBFUZdq7eOV0d8UE2\n/g4S+Ism+9QKImOmmi6MgGIKPyjIHlQGcOUZxulO7QKBgQD2QJL27VpDhCIsRG09\nLM3TqfFhbczJEZtofQGzIsz53zCr7kYsQWT1IJnuuFald3BhgNtPbp9SvRsFa1Tb\nVK5514wi1Q0BdEiDyptXn4vmbzSV0aEQEY19A3ujyUtVkBrTgr9ah/8SZBKCUF17\nBjMGeuphe6O2CrJvmjc6bPWS6wKBgQDy1C+JidQn+iJhO0Bj1OaXCfiGdIy0gVYk\nZKu0ZUWvoc4u2mKZuOc5o1t1wDaROO9B9cEH0dXDzf4C9+iyuguEKRIeIpWUA6aC\n+ed9eG7I9a4fVSv2CHQ7hIuvzFpJy67tP7xl4sUEItj8SAnwj+Hf1JnWYT+pckR7\nWGrP3/BmVQKBgFwcN1zJ15OdnzKzvbC+S5c64CEzcwBa56ij6bjZ8ZYdmBUXoYP4\nSg0uzqVuqmpmTNEL4/zIQiwutCbIyQrpmAHXUIHO83hxyJYTeRvDgA8H1cGckgRy\nrFvwq5TOPLGan44yP+VbLVvxtsKr0Outm/R2kak5GDmFsszwAGyISStVAoGAHeiU\nklQvlVzxrxglLiai4CeSPL1ON01W1tSvcWCn3KIJSywKyPRFRowgT7iFAA4LKgyi\n4duugJd2mdb/CkRv9q84VA3eboSkla1CHeofexEHiURsTbls14fTzKtW05AK053u\nDn6H1aKVJz2YO9D8+RyudgE0XiJ83NRfE4t5iKECgYEAxe/APlnndnv92vLdbVf7\nOawfWzzFnxY9JEvJsXVzdAftmwCCMeq5yVpn2U4ubuV/H5MlDpWRjslmDgcr50/Z\nedL1Q427RuWm2hnHsUxc/hPjHaMDXSXY1puuxYinyCPb9iN85eamR+6OL7810ib0\nku10DEEEI0VaDRXtzYYdjPg=\n-----END PRIVATE KEY-----\n",
          "client_email":
              "firebase-adminsdk-fbsvc@wechat-1316d.iam.gserviceaccount.com",
          "client_id": "116348973093144910719",
          "auth_uri": "https://accounts.google.com/o/oauth2/auth",
          "token_uri": "https://oauth2.googleapis.com/token",
          "auth_provider_x509_cert_url":
              "https://www.googleapis.com/oauth2/v1/certs",
          "client_x509_cert_url":
              "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40wechat-1316d.iam.gserviceaccount.com",
          "universe_domain": "googleapis.com",
        }),
        [fMessagingScope],
      );
      _token = client.credentials.accessToken.data;
      return _token;
    } catch (e) {
      log('$e');
      return null;
    }
  }
}
