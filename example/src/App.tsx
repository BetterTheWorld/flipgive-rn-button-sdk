import { useState } from 'react';
import {
  StatusBar,
  StyleSheet,
  useColorScheme,
  View,
  Text,
  TouchableOpacity,
  Alert,
  ScrollView,
} from 'react-native';
import {
  SafeAreaProvider,
  useSafeAreaInsets,
} from 'react-native-safe-area-context';

import {
  startPurchasePath,
  clearAllData,
  setIdentifier,
  initializeSDK,
} from '@flipgive/rn-button-sdk';

// Mock promotion data for testing
const MOCK_PROMOTION_DATA = {
  merchantName: 'Sample Store',
  rewardText: '2% Cashback',
  featuredPromotion: {
    id: '9482',
    couponCode: '',
    description: 'THIS WEEK! Take 20% off Sitewide 4% Cashback',
    endsAt: '2025-09-21T03:59:00Z',
    startsAt: '2025-07-11T17:00:00Z',
  },
  promotions: [
    {
      id: '1234',
      couponCode: 'SAVE15',
      description: 'Summer Clearance Sale! Save 15% on all items + 2% Cashback',
      endsAt: '2025-07-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '5678',
      couponCode: '',
      description: 'New Customer Special: 10% off first order + 1.5% Cashback',
      endsAt: '2025-12-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '9101',
      couponCode: 'WEEKEND20',
      description: 'Weekend Flash Sale! 20% off select items + 3% Cashback',
      endsAt: '2025-07-07T23:59:59Z',
      startsAt: '2025-07-05T00:00:00Z',
    },
    {
      id: '1121',
      couponCode: 'BULK10',
      description: 'Buy 3+ items and save 10% + 2% Cashback',
      endsAt: '2025-07-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
  ],
};

function App() {
  const isDarkMode = useColorScheme() === 'dark';

  return (
    <SafeAreaProvider>
      <StatusBar barStyle={isDarkMode ? 'light-content' : 'dark-content'} />
      <AppContent />
    </SafeAreaProvider>
  );
}

function AppContent() {
  const safeAreaInsets = useSafeAreaInsets();
  const [isInitialized, setIsInitialized] = useState(false);
  const [status, setStatus] = useState('Not initialized');

  const handleInitialize = async () => {
    try {
      setStatus('Initializing...');
      const result = await initializeSDK();
      setIsInitialized(result);
      setStatus('Initialized successfully');
      Alert.alert('Success', 'Button SDK initialized successfully');
    } catch (error: any) {
      setStatus(`Error: ${error.message}`);
      Alert.alert('Error', error.message);
    }
  };

  const handleStartPurchasePath = async () => {
    try {
      setStatus('Starting purchase path...');
      await startPurchasePath({
        url: 'https://www.sephora.com/',
        token: 'xxxxxxxxx',
        headerTitle: 'Sample Store',
        headerSubtitle: 'Testing Button SDK with Promotions',
        headerTitleColor: '#ffffff',
        headerSubtitleColor: '#ffffff',
        headerBackgroundColor: '#074A7B',
        headerTintColor: '#ffffff',
        footerBackgroundColor: '#074A7B',
        footerTintColor: '#ffffff',
        closeOnPromotionClick: true,
        exitConfirmation: {
          enabled: true,
          title: 'Exit Confirmation',
          message: 'Are you sure you want to leave?',
          stayButtonLabel: 'Stay',
          leaveButtonLabel: 'Leave',
        },
      });
      setStatus('Purchase path started');
      Alert.alert('Success', 'Purchase path started successfully');
    } catch (error: any) {
      setStatus(`Error: ${error.message}`);
      Alert.alert('Error', error.message);
    }
  };

  const handleSetIdentifier = () => {
    try {
      setIdentifier('test-user-123');
      setStatus('User identifier set');
      Alert.alert('Success', 'User identifier set to: test-user-123');
    } catch (error: any) {
      setStatus(`Error: ${error.message}`);
      Alert.alert('Error', error.message);
    }
  };

  const handleStartPurchasePathWithPromotions = async () => {
    try {
      setStatus('Starting purchase path with promotions...');
      await startPurchasePath({
        url: 'https://www.sephora.com/',
        token: 'xxxxxxxx',
        headerTitle: MOCK_PROMOTION_DATA.merchantName,
        headerSubtitle: MOCK_PROMOTION_DATA.rewardText,
        headerTitleColor: '#ffffff',
        headerSubtitleColor: '#ffffff',
        headerBackgroundColor: '#074A7B',
        headerTintColor: '#ffffff',
        footerBackgroundColor: '#074A7B',
        footerTintColor: '#ffffff',
        closeOnPromotionClick: true,
        exitConfirmation: {
          enabled: true,
          title: 'Leaving so soon?',
          message: 'If you exit now, you might miss your cashback.',
          stayButtonLabel: 'Keep shopping',
          leaveButtonLabel: 'Leave anyway',
        },
        promotionData: MOCK_PROMOTION_DATA,
        promotionBadgeLabel: `${MOCK_PROMOTION_DATA.promotions.length} deals`,
        promotionListTitle: 'Deals!',
        promotionBadgeFontSize: 14,
        onPromotionClick: async (promotionId: string) => {
          console.log('Promotion clicked:', promotionId);

          // Simulate API call - in real app this would be your GraphQL mutation
          await new Promise((resolve) => setTimeout(resolve, 1000));

          return {
            url: 'https://example.com',
            token: 'new-token-for-promotion',
          };
        },
      });
      setStatus('Purchase path with promotions started');
    } catch (error: any) {
      setStatus(`Error: ${error.message}`);
      Alert.alert('Error', error.message);
    }
  };

  const handleClearData = () => {
    clearAllData();
    setStatus('Data cleared');
    Alert.alert('Success', 'Button SDK data cleared');
  };

  return (
    <View style={[styles.container, { paddingTop: safeAreaInsets.top }]}>
      <ScrollView style={styles.content}>
        <Text style={styles.title}>Button SDK Test</Text>

        <View style={styles.statusContainer}>
          <Text style={styles.statusLabel}>Status:</Text>
          <Text style={styles.statusText}>{status}</Text>
          <Text style={styles.initStatus}>
            Initialized: {isInitialized ? '✅' : '❌'}
          </Text>
        </View>

        <View style={styles.buttonContainer}>
          <TouchableOpacity style={styles.button} onPress={handleInitialize}>
            <Text style={styles.buttonText}>Initialize SDK</Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.button, !isInitialized && styles.buttonDisabled]}
            onPress={handleStartPurchasePath}
            disabled={!isInitialized}
          >
            <Text style={styles.buttonText}>Start Purchase Path</Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.button, !isInitialized && styles.buttonDisabled]}
            onPress={handleStartPurchasePathWithPromotions}
            disabled={!isInitialized}
          >
            <Text style={styles.buttonText}>Open Browser with Promotions</Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.button, !isInitialized && styles.buttonDisabled]}
            onPress={handleSetIdentifier}
            disabled={!isInitialized}
          >
            <Text style={styles.buttonText}>Set User Identifier</Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.button, styles.clearButton]}
            onPress={handleClearData}
          >
            <Text style={styles.buttonText}>Clear Data</Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f8f9fa',
  },
  content: {
    padding: 16,
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    textAlign: 'center',
    marginBottom: 24,
  },
  statusContainer: {
    backgroundColor: '#fff',
    padding: 16,
    borderRadius: 8,
    marginBottom: 24,
  },
  statusLabel: {
    fontSize: 16,
    fontWeight: '600',
    marginBottom: 8,
  },
  statusText: {
    fontSize: 14,
    marginBottom: 8,
  },
  initStatus: {
    fontSize: 14,
    fontWeight: '600',
  },
  buttonContainer: {
    gap: 12,
  },
  button: {
    backgroundColor: '#007AFF',
    padding: 16,
    borderRadius: 8,
    alignItems: 'center',
  },
  buttonDisabled: {
    backgroundColor: '#d1d5db',
  },
  clearButton: {
    backgroundColor: '#ef4444',
  },
  buttonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
});

export default App;
