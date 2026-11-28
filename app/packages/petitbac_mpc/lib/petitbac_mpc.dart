/// Native side: ios/Classes/PetitbacMpcPlugin.swift. The Dart side lives in
/// the app (lib/nearby/bluetooth_ios.dart) and talks to it through the
/// `petitbac/mpc` method channel and `petitbac/mpc/events` event channel.
library;

const mpcMethodChannel = 'petitbac/mpc';
const mpcEventChannel = 'petitbac/mpc/events';
