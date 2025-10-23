import { NativeModules, NativeEventEmitter, Platform } from 'react-native';

const LINKING_ERROR =
  `The package 'rn-button-sdk' doesn't seem to be linked. Make sure: \n\n` +
  Platform.select({ ios: "- You have run 'pod install'\n", default: '' }) +
  '- You rebuilt the app after installing the package\n' +
  '- You are not using Expo Go\n';

const RnButtonSdk = NativeModules.RnButtonSdk;

if (!RnButtonSdk) {
  throw new Error(LINKING_ERROR);
}

const eventEmitter = new NativeEventEmitter(RnButtonSdk);

// Store the current listener to avoid accumulation
let currentPromotionListener: any = null;

export interface Identifier {
  [key: string]: any;
}

export interface ExitConfirmation {
  enabled: boolean;
  title: string;
  message: string;
  stayButtonLabel: string;
  leaveButtonLabel: string;
}

export interface PromotionData {
  promotions: Array<{
    id: string;
    description: string;
    couponCode?: string;
    startsAt?: string;
    endsAt?: string;
    [key: string]: any;
  }>;
  featuredPromotion?: {
    id: string;
    description: string;
    [key: string]: any;
  };
  merchantName?: string;
  rewardText?: string;
}

export interface StartPurchasePathOptions {
  url: string;
  token?: string;
  headerTitle?: string;
  headerSubtitle?: string;
  headerTitleColor?: string;
  headerSubtitleColor?: string;
  headerBackgroundColor?: string;
  headerTintColor?: string;
  footerBackgroundColor?: string;
  footerTintColor?: string;
  exitConfirmation?: ExitConfirmation;
  promotionData?: PromotionData;
  promotionBadgeLabel?: string;
  promotionListTitle?: string;
  promotionBadgeFontSize?: number;
  closeOnPromotionClick?: boolean;
  onPromotionClick?: (
    promotionId: string
  ) => Promise<{ url: string; token: string }>;
}

export async function startPurchasePath(options: StartPurchasePathOptions) {
  // Clean up previous listener if exists
  if (currentPromotionListener) {
    currentPromotionListener.remove();
    currentPromotionListener = null;
  }

  // don't send promotionData if empty
  const sanitizedOptions = { ...options };
  if (
    options.promotionData &&
    !Array.isArray(options.promotionData.promotions)
  ) {
    console.warn(
      'promotionData.promotions is not an array, removing promotionData to prevent crash'
    );
    sanitizedOptions.promotionData = undefined;
  }

  // Set up new event listener if callback is provided
  if (options.onPromotionClick) {
    currentPromotionListener = eventEmitter.addListener(
      'onPromotionClick',
      async (...args: any[]) => {
        const event = args[0] as {
          promotionId: string;
          closeOnPromotionClick: boolean;
        };
        try {
          // Show loader
          if (Platform.OS === 'android') {
            // Android loader will be shown natively
          } else {
            // iOS loader will be shown natively
          }

          const result = await options.onPromotionClick!(event.promotionId);

          // Note: Browser dismiss is handled automatically on native side
          // based on closeOnPromotionClick setting

          // Start new purchase path
          await startPurchasePath({
            ...options,
            url: result.url,
            token: result.token,
          });
        } catch (error) {
          console.error('Error handling promotion click:', error);
          // Hide loader on error
          if (Platform.OS === 'android') {
            // Android will handle loader cleanup
          } else {
            // iOS will handle loader cleanup
          }
        }
      }
    );
  }

  // Remove onPromotionClick from sanitized options since it's not serializable
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  const { onPromotionClick, ...nativeOptions } = sanitizedOptions;

  return await RnButtonSdk.startPurchasePath(nativeOptions);
}

export function clearAllData() {
  return RnButtonSdk.clearAllData();
}

export function setIdentifier(id: string) {
  return RnButtonSdk.setIdentifier(id);
}

export async function initializeSDK(): Promise<boolean> {
  return await RnButtonSdk.initializeSDK();
}

export function closePurchasePath() {
  return RnButtonSdk.closePurchasePath();
}
