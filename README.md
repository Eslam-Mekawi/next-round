# NextRound

NextRound keeps track of my job applications: where I applied, for what, when,
where each one stands, and why it ended the way it did.

The point is to learn from the rejections. Every application can carry the reason
or the feedback I got, and one screen collects the reasons that keep coming back
into a list of things to work on before the next application.

## Features

- Add an application with the company, the role, the date and the status
  (Applied, Replied, Interview, Rejected)
- A summary card counts how many applications are in each status
- Filter the list by status, search by company or role, and sort it newest
  first or oldest first
- An application with no answer for 14 days shows a warning, so nothing goes quiet
- Write the reason or the feedback on any application
- A "What to improve" screen collects the reasons that repeat, the most
  frequent first, so the same mistake is not repeated
- Tap an application to open its details: every field, the reason, and the
  buttons to change it or delete it from there
- Swipe an application to the left to delete it, with Undo
- Everything is saved on the device (shared_preferences)

## Run it

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. In this folder, run `flutter create .` once to generate the platform folders (android, ios, and so on). It keeps the existing `lib/main.dart` and `pubspec.yaml`.
3. Run `flutter pub get`
4. Run `flutter run`

## Project layout

- `lib/main.dart`: the screen, the list and the summary
- `lib/application.dart`: the JobApplication model, the status list and small helpers
- `lib/application_dialog.dart`: the form to add an application or change one
- `lib/application_detail.dart`: the details page for one application
- `lib/application_storage.dart`: saving and loading the applications on the device
- `lib/insights_page.dart`: the screen with the reasons that keep coming back
- `test/application_test.dart`: unit tests for the model and the small helpers

## Status

Practice project. Next ideas: a reminder to follow up after two weeks, and a small
history of how each company answered.
