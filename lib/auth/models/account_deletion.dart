//
//  pushlog
//  account_deletion.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// How asking for an account to be deleted ended.
enum AccountDeletion {
  /// Nothing is left of it, on the server or on this phone.
  done,

  /// They closed the window that asks them to sign in once more.
  backedOut,

  /// Nothing was deleted, unless the server did and its answer got lost.
  /// Asking again is right either way.
  failed,

  /// The server has let go of everything. Their sign-in is still there, and
  /// so is what this phone has.
  unfinished,

  /// The account was gone, and they have started a new one on another phone
  /// since. That one is as it was. This phone is ready to open it.
  startedAgain,
}
