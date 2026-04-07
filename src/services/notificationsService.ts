import * as Notifications from 'expo-notifications';

export const notificationsService = {
  async registerPushToken() {
    const { status } = await Notifications.requestPermissionsAsync();
    if (status !== 'granted') return null;

    const token = await Notifications.getExpoPushTokenAsync();

    // TODO(sports-api): Save this push token to your backend for each user device.
    // TODO(sports-api): Trigger notifications when a followed event has fight start/result updates.
    return token.data;
  }
};
