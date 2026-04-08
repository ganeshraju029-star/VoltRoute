// ============================================================
// VoltRoute — Application Services
// ============================================================

import {
    auth, rtdb, googleProvider, IS_DEMO_MODE,
    onAuthStateChanged, signInWithEmailAndPassword, createUserWithEmailAndPassword,
    signInWithPopup, signOut, sendPasswordResetEmail, sendEmailVerification,
    ref, set, get, push, update, remove
} from './firebase-config.js';

// Re-export for pages that need it
export { IS_DEMO_MODE };

// ============================================================
// INDIAN STATE ELECTRICITY RATES (₹ per kWh)
// ============================================================
export const STATE_RATES = {
    "Andhra Pradesh": { homeRate: 7.0, publicRate: 12.0 },
    "Assam": { homeRate: 6.5, publicRate: 11.0 },
    "Bihar": { homeRate: 6.0, publicRate: 10.5 },
    "Chhattisgarh": { homeRate: 5.5, publicRate: 10.0 },
    "Delhi": { homeRate: 5.0, publicRate: 14.0 },
    "Goa": { homeRate: 4.5, publicRate: 11.0 },
    "Gujarat": { homeRate: 5.5, publicRate: 12.0 },
    "Haryana": { homeRate: 6.0, publicRate: 13.0 },
    "Himachal Pradesh": { homeRate: 4.0, publicRate: 10.0 },
    "Jharkhand": { homeRate: 5.5, publicRate: 10.5 },
    "Karnataka": { homeRate: 6.5, publicRate: 13.0 },
    "Kerala": { homeRate: 7.5, publicRate: 12.0 },
    "Madhya Pradesh": { homeRate: 6.0, publicRate: 11.5 },
    "Maharashtra": { homeRate: 8.0, publicRate: 14.0 },
    "Odisha": { homeRate: 5.0, publicRate: 10.0 },
    "Punjab": { homeRate: 6.0, publicRate: 11.5 },
    "Rajasthan": { homeRate: 7.0, publicRate: 12.5 },
    "Tamil Nadu": { homeRate: 6.5, publicRate: 12.0 },
    "Telangana": { homeRate: 7.0, publicRate: 13.0 },
    "Uttar Pradesh": { homeRate: 6.0, publicRate: 11.0 },
    "West Bengal": { homeRate: 6.5, publicRate: 11.5 }
};

// ============================================================
// INDIAN CHARGING STATIONS (Demo Seed Data)
// ============================================================
export const CHARGING_STATIONS = [
    { id: "st_001", name: "Tata Power EZ Charge - Kochi Marine", city: "Kochi", state: "Kerala", lat: 9.9312, lng: 76.2673, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 12, isBatterySwapAvailable: false, isActive: true },
    { id: "st_002", name: "KSEB EV Hub - Trivandrum", city: "Trivandrum", state: "Kerala", lat: 8.5241, lng: 76.9366, stationType: "Fast Charger", connectorTypes: ["CCS2", "CHAdeMO"], pricePerUnit: 11, isBatterySwapAvailable: false, isActive: true },
    { id: "st_003", name: "ChargeHub - Kochi East", city: "Kochi", state: "Kerala", lat: 9.9816, lng: 76.2999, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 12, isBatterySwapAvailable: false, isActive: true },
    { id: "st_004", name: "Ather Grid - Koramangala", city: "Bengaluru", state: "Karnataka", lat: 12.9352, lng: 77.6245, stationType: "Fast Charger", connectorTypes: ["Ather"], pricePerUnit: 0, isBatterySwapAvailable: true, isActive: true },
    { id: "st_005", name: "BESCOM EV Station - Indiranagar", city: "Bengaluru", state: "Karnataka", lat: 12.9784, lng: 77.6408, stationType: "Standard Charger", connectorTypes: ["Type2", "IEC60309"], pricePerUnit: 13, isBatterySwapAvailable: false, isActive: true },
    { id: "st_006", name: "Tata Power - Whitefield", city: "Bengaluru", state: "Karnataka", lat: 12.9698, lng: 77.7500, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2", "CHAdeMO"], pricePerUnit: 14, isBatterySwapAvailable: false, isActive: true },
    { id: "st_007", name: "BPCL EV Hub - Connaught Place", city: "Delhi", state: "Delhi", lat: 28.6315, lng: 77.2167, stationType: "Fast Charger", connectorTypes: ["CCS2", "CHAdeMO", "Type2"], pricePerUnit: 14, isBatterySwapAvailable: false, isActive: true },
    { id: "st_008", name: "Fortum Charge - Nehru Place", city: "Delhi", state: "Delhi", lat: 28.5494, lng: 77.2530, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 15, isBatterySwapAvailable: false, isActive: true },
    { id: "st_009", name: "Ather Grid - Powai", city: "Mumbai", state: "Maharashtra", lat: 19.1176, lng: 72.9060, stationType: "Fast Charger", connectorTypes: ["Ather"], pricePerUnit: 0, isBatterySwapAvailable: true, isActive: true },
    { id: "st_010", name: "MSEDCL Charging Hub - Bandra", city: "Mumbai", state: "Maharashtra", lat: 19.0596, lng: 72.8295, stationType: "Standard Charger", connectorTypes: ["Type2", "CCS2"], pricePerUnit: 14, isBatterySwapAvailable: false, isActive: true },
    { id: "st_011", name: "Tata Power - OMR", city: "Chennai", state: "Tamil Nadu", lat: 12.9165, lng: 80.2275, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 12, isBatterySwapAvailable: false, isActive: true },
    { id: "st_012", name: "TANGEDCO EV Point - T. Nagar", city: "Chennai", state: "Tamil Nadu", lat: 13.0418, lng: 80.2341, stationType: "Standard Charger", connectorTypes: ["Type2"], pricePerUnit: 11, isBatterySwapAvailable: false, isActive: true },
    { id: "st_013", name: "CESC EV Station - Salt Lake", city: "Kolkata", state: "West Bengal", lat: 22.5804, lng: 88.4129, stationType: "Standard Charger", connectorTypes: ["Type2", "CCS2"], pricePerUnit: 11, isBatterySwapAvailable: false, isActive: true },
    { id: "st_014", name: "Battery Swap - Ather Calicut", city: "Kozhikode", state: "Kerala", lat: 11.2588, lng: 75.7804, stationType: "Battery Swap", connectorTypes: ["Ather"], pricePerUnit: 0, isBatterySwapAvailable: true, isActive: true },
    { id: "st_015", name: "Kazam EV - Hyderabad HITEC", city: "Hyderabad", state: "Telangana", lat: 17.4474, lng: 78.3762, stationType: "Fast Charger", connectorTypes: ["CCS2", "CHAdeMO", "Type2"], pricePerUnit: 13, isBatterySwapAvailable: false, isActive: true },
    { id: "st_016", name: "HPCL EV Point - Pune", city: "Pune", state: "Maharashtra", lat: 18.5204, lng: 73.8567, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 13, isBatterySwapAvailable: false, isActive: true },
    { id: "st_017", name: "Ather Grid - Madurai", city: "Madurai", state: "Tamil Nadu", lat: 9.9252, lng: 78.1198, stationType: "Fast Charger", connectorTypes: ["Ather"], pricePerUnit: 0, isBatterySwapAvailable: true, isActive: true },
    { id: "st_018", name: "Statiq - Jaipur", city: "Jaipur", state: "Rajasthan", lat: 26.9124, lng: 75.7873, stationType: "Fast Charger", connectorTypes: ["CCS2", "Type2"], pricePerUnit: 12, isBatterySwapAvailable: false, isActive: true },
    { id: "st_019", name: "Tata Power - Lucknow", city: "Lucknow", state: "Uttar Pradesh", lat: 26.8467, lng: 80.9462, stationType: "Standard Charger", connectorTypes: ["Type2", "CCS2"], pricePerUnit: 11, isBatterySwapAvailable: false, isActive: true },
    { id: "st_020", name: "ChargeZone - Ahmedabad SG", city: "Ahmedabad", state: "Gujarat", lat: 23.0225, lng: 72.5714, stationType: "Fast Charger", connectorTypes: ["CCS2", "CHAdeMO"], pricePerUnit: 12, isBatterySwapAvailable: false, isActive: true }
];

// ============================================================
// EV VEHICLE PRESETS (Indian Market)
// ============================================================
export const VEHICLE_PRESETS = [
    { name: "Tata Nexon EV Max", type: "EV SUV", batteryCapacity: 40.5, efficiencyKmPerKwh: 8.5, fullRangeKm: 437, connectorType: "CCS2", chargingTime: "56 min (DC Fast)" },
    { name: "Tata Nexon EV", type: "EV SUV", batteryCapacity: 30.2, efficiencyKmPerKwh: 8.0, fullRangeKm: 312, connectorType: "CCS2", chargingTime: "56 min (DC Fast)" },
    { name: "MG ZS EV", type: "EV SUV", batteryCapacity: 50.3, efficiencyKmPerKwh: 7.5, fullRangeKm: 461, connectorType: "CCS2", chargingTime: "50 min (DC Fast)" },
    { name: "Hyundai Kona Electric", type: "EV SUV", batteryCapacity: 39.2, efficiencyKmPerKwh: 8.2, fullRangeKm: 452, connectorType: "CCS2", chargingTime: "57 min (DC Fast)" },
    { name: "Tata Tiago EV", type: "EV Hatchback", batteryCapacity: 24.0, efficiencyKmPerKwh: 9.0, fullRangeKm: 315, connectorType: "CCS2", chargingTime: "57 min (DC Fast)" },
    { name: "Mahindra XUV400", type: "EV SUV", batteryCapacity: 39.4, efficiencyKmPerKwh: 7.8, fullRangeKm: 456, connectorType: "CCS2", chargingTime: "50 min (DC Fast)" },
    { name: "BYD Atto 3", type: "EV SUV", batteryCapacity: 60.5, efficiencyKmPerKwh: 7.0, fullRangeKm: 521, connectorType: "CCS2", chargingTime: "50 min (DC Fast)" },
    { name: "Ather 450X", type: "EV Scooter", batteryCapacity: 3.7, efficiencyKmPerKwh: 32.0, fullRangeKm: 118, connectorType: "Ather", chargingTime: "4h (Home)" },
    { name: "Ola S1 Pro", type: "EV Scooter", batteryCapacity: 3.97, efficiencyKmPerKwh: 38.0, fullRangeKm: 151, connectorType: "Portable", chargingTime: "5h (Home)" },
    { name: "TVS iQube", type: "EV Scooter", batteryCapacity: 3.4, efficiencyKmPerKwh: 30.0, fullRangeKm: 100, connectorType: "Portable", chargingTime: "5h (Home)" },
    { name: "Custom Vehicle", type: "Custom", batteryCapacity: 40, efficiencyKmPerKwh: 8.0, fullRangeKm: 320, connectorType: "CCS2", chargingTime: "60 min" }
];

// ============================================================
// METRO CITIES
// ============================================================
export const METRO_CITIES = [
    { id: "kochi", cityName: "Kochi", state: "Kerala", lat: 9.9312, lng: 76.2673, isMetroSupported: true },
    { id: "trivandrum", cityName: "Trivandrum", state: "Kerala", lat: 8.5241, lng: 76.9366, isMetroSupported: true },
    { id: "bengaluru", cityName: "Bengaluru", state: "Karnataka", lat: 12.9716, lng: 77.5946, isMetroSupported: true },
    { id: "chennai", cityName: "Chennai", state: "Tamil Nadu", lat: 13.0827, lng: 80.2707, isMetroSupported: true },
    { id: "mumbai", cityName: "Mumbai", state: "Maharashtra", lat: 19.0760, lng: 72.8777, isMetroSupported: true },
    { id: "delhi", cityName: "Delhi", state: "Delhi", lat: 28.6139, lng: 77.2090, isMetroSupported: true },
    { id: "hyderabad", cityName: "Hyderabad", state: "Telangana", lat: 17.3850, lng: 78.4867, isMetroSupported: true },
    { id: "kolkata", cityName: "Kolkata", state: "West Bengal", lat: 22.5726, lng: 88.3639, isMetroSupported: true },
    { id: "pune", cityName: "Pune", state: "Maharashtra", lat: 18.5204, lng: 73.8567, isMetroSupported: true },
    { id: "ahmedabad", cityName: "Ahmedabad", state: "Gujarat", lat: 23.0225, lng: 72.5714, isMetroSupported: true },
    { id: "jaipur", cityName: "Jaipur", state: "Rajasthan", lat: 26.9124, lng: 75.7873, isMetroSupported: true },
    { id: "lucknow", cityName: "Lucknow", state: "Uttar Pradesh", lat: 26.8467, lng: 80.9462, isMetroSupported: true }
];

// ============================================================
// AUTH SERVICE
// ============================================================
export const AuthService = {
    currentUser: null,
    userProfile: null,

    init(callback) {
        // In demo mode, skip Firebase auth entirely and use localStorage demo user
        if (IS_DEMO_MODE) {
            const demoUser = JSON.parse(localStorage.getItem('vr_demo_user') || 'null');
            this.currentUser = demoUser ? { uid: demoUser.uid || 'demo_uid_001', email: demoUser.email, displayName: demoUser.name } : null;
            this.userProfile = demoUser;
            if (callback) callback(this.currentUser);
            return;
        }

        onAuthStateChanged(auth, async (user) => {
            this.currentUser = user;
            if (user) {
                try {
                    const snap = await get(ref(rtdb, `users/${user.uid}`));
                    this.userProfile = snap.exists() ? snap.val() : null;
                } catch (e) {
                    console.warn('RTDB offline — using local profile');
                    this.userProfile = {
                        uid: user.uid,
                        name: user.displayName || 'EV User',
                        email: user.email,
                        photoURL: user.photoURL || '',
                        role: 'user',
                        preferredState: 'Kerala',
                        defaultVehicleId: null,
                        createdAt: new Date().toISOString()
                    };
                }
            } else {
                this.userProfile = null;
            }
            if (callback) callback(user);
        });
    },

    async signUpWithEmail(name, email, password) {
        const cred = await createUserWithEmailAndPassword(auth, email, password);
        await set(ref(rtdb, `users/${cred.user.uid}`), {
            uid: cred.user.uid,
            name: name,
            email: email,
            photoURL: '',
            role: 'user',
            preferredState: 'Kerala',
            defaultVehicleId: null,
            createdAt: new Date().toISOString()
        });
        try { await sendEmailVerification(cred.user); } catch (e) { console.warn('Email verification skipped:', e); }
        return cred.user;
    },

    async loginWithEmail(email, password) {
        const cred = await signInWithEmailAndPassword(auth, email, password);
        return cred.user;
    },

    async loginWithGoogle() {
        const cred = await signInWithPopup(auth, googleProvider);
        const snap = await get(ref(rtdb, `users/${cred.user.uid}`));
        if (!snap.exists()) {
            await set(ref(rtdb, `users/${cred.user.uid}`), {
                uid: cred.user.uid,
                name: cred.user.displayName || '',
                email: cred.user.email,
                photoURL: cred.user.photoURL || '',
                role: 'user',
                preferredState: 'Kerala',
                defaultVehicleId: null,
                createdAt: new Date().toISOString()
            });
        }
        return cred.user;
    },

    async resetPassword(email) {
        await sendPasswordResetEmail(auth, email);
    },

    async logout() {
        await signOut(auth);
    },

    async updateProfile(uid, updates) {
        if (IS_DEMO_MODE) {
            const demo = JSON.parse(localStorage.getItem('vr_demo_user') || '{}');
            localStorage.setItem('vr_demo_user', JSON.stringify({ ...demo, ...updates }));
            this.userProfile = { ...this.userProfile, ...updates };
            return;
        }
        try {
            await update(ref(rtdb, `users/${uid}`), { ...updates, updatedAt: new Date().toISOString() });
            this.userProfile = { ...this.userProfile, ...updates };
        } catch (e) {
            console.warn('RTDB updateProfile failed:', e);
        }
    },

    async getProfile(uid) {
        if (IS_DEMO_MODE) return this.userProfile;
        try {
            const snap = await get(ref(rtdb, `users/${uid}`));
            return snap.exists() ? snap.val() : null;
        } catch (e) {
            return this.userProfile;
        }
    },

    isLoggedIn() {
        return !!this.currentUser;
    },

    guardPage(redirectUrl = '/app/authentication/code.html') {
        if (!this.currentUser) {
            window.location.href = redirectUrl;
            return false;
        }
        return true;
    }
};

// ============================================================
// VEHICLE SERVICE
// ============================================================
export const VehicleService = {
    _localVehicles: IS_DEMO_MODE ? [
        { id: 'v_demo_1', vehicleName: 'Tata Nexon EV Max', type: 'EV SUV', batteryCapacity: 40.5, efficiencyKmPerKwh: 8.5, fullRangeKm: 437, connectorType: 'CCS2', createdAt: new Date().toISOString() },
        { id: 'v_demo_2', vehicleName: 'Ather 450X', type: 'EV Scooter', batteryCapacity: 3.7, efficiencyKmPerKwh: 32.0, fullRangeKm: 118, connectorType: 'Ather', createdAt: new Date().toISOString() }
    ] : [],

    async getVehicles(userId) {
        if (IS_DEMO_MODE) return this._localVehicles;
        try {
            const snap = await get(ref(rtdb, `users/${userId}/vehicles`));
            if (!snap.exists()) return [];
            const vehicles = Object.entries(snap.val()).map(([id, v]) => ({ id, ...v }));
            this._localVehicles = vehicles;
            return vehicles;
        } catch (e) {
            console.warn('RTDB offline — using local vehicles');
            return this._localVehicles;
        }
    },

    async addVehicle(userId, vehicleData) {
        const data = { ...vehicleData, userId, createdAt: new Date().toISOString() };
        if (!IS_DEMO_MODE) {
            try {
                const newRef = push(ref(rtdb, `users/${userId}/vehicles`));
                data.id = newRef.key;
                await set(newRef, data);
            } catch (e) {
                data.id = 'local_' + Date.now();
                console.warn('RTDB offline — saved locally');
            }
        } else {
            data.id = 'local_' + Date.now();
        }
        this._localVehicles.push(data);
        return data;
    },

    async updateVehicle(userId, vehicleId, updates) {
        try {
            await update(ref(rtdb, `users/${userId}/vehicles/${vehicleId}`), updates);
        } catch (e) { console.warn('RTDB offline'); }
        const idx = this._localVehicles.findIndex(v => v.id === vehicleId);
        if (idx >= 0) Object.assign(this._localVehicles[idx], updates);
    },

    async deleteVehicle(userId, vehicleId) {
        try {
            await remove(ref(rtdb, `users/${userId}/vehicles/${vehicleId}`));
        } catch (e) { console.warn('RTDB offline'); }
        this._localVehicles = this._localVehicles.filter(v => v.id !== vehicleId);
    }
};

// ============================================================
// TRIP SERVICE
// ============================================================
export const TripService = {
    _localTrips: IS_DEMO_MODE ? [
        { id: 'demo_1', source: 'Kochi', destination: 'Trivandrum', distanceKm: 210, durationMin: 255, batteryStartPercent: 68, batteryEndPercent: 14, energyNeededKwh: 6.56, estimatedCost: 79, routeType: 'ev_friendly', status: 'completed', vehicleName: 'Ather 450X', createdAt: '2026-04-06T08:30:00Z' },
        { id: 'demo_2', source: 'Bengaluru', destination: 'Mysuru', distanceKm: 150, durationMin: 180, batteryStartPercent: 90, batteryEndPercent: 35, energyNeededKwh: 18.75, estimatedCost: 244, routeType: 'fastest', status: 'completed', vehicleName: 'Tata Nexon EV Max', createdAt: '2026-04-05T14:15:00Z' },
        { id: 'demo_3', source: 'Delhi', destination: 'Agra', distanceKm: 230, durationMin: 240, batteryStartPercent: 100, batteryEndPercent: 22, energyNeededKwh: 28.75, estimatedCost: 403, routeType: 'fastest', status: 'completed', vehicleName: 'MG ZS EV', createdAt: '2026-04-04T06:00:00Z' },
        { id: 'demo_4', source: 'Mumbai', destination: 'Pune', distanceKm: 149, durationMin: 165, batteryStartPercent: 85, batteryEndPercent: 40, energyNeededKwh: 19.87, estimatedCost: 278, routeType: 'eco_friendly', status: 'completed', vehicleName: 'Hyundai Kona Electric', createdAt: '2026-04-03T10:00:00Z' },
        { id: 'demo_5', source: 'Chennai', destination: 'Pondicherry', distanceKm: 155, durationMin: 180, batteryStartPercent: 95, batteryEndPercent: 45, energyNeededKwh: 19.38, estimatedCost: 232, routeType: 'fastest', status: 'planned', vehicleName: 'Tata Nexon EV', createdAt: '2026-04-08T09:00:00Z' },
        { id: 'demo_6', source: 'Hyderabad', destination: 'Warangal', distanceKm: 150, durationMin: 165, batteryStartPercent: 100, batteryEndPercent: 52, energyNeededKwh: 21.43, estimatedCost: 279, routeType: 'fastest', status: 'planned', vehicleName: 'Mahindra XUV400', createdAt: '2026-04-09T07:00:00Z' }
    ] : [],

    _storageKey(userId) {
        return `vr_trips_${userId || 'demo_user'}`;
    },

    _readFromStorage(userId) {
        try {
            const raw = localStorage.getItem(this._storageKey(userId));
            const parsed = raw ? JSON.parse(raw) : [];
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    },

    _writeToStorage(userId, trips) {
        try {
            localStorage.setItem(this._storageKey(userId), JSON.stringify(trips || []));
        } catch (e) {
            // ignore quota/unavailable storage
        }
    },

    _ensureInitialized(userId) {
        if (this._initializedForUserId === userId) return;
        this._initializedForUserId = userId;

        const persisted = this._readFromStorage(userId);

        // In demo mode we want demo seed trips + any persisted edits (de-duped by id).
        // In non-demo mode, persisted trips act as an offline cache.
        const seed = IS_DEMO_MODE ? this._localTrips : [];
        const byId = new Map();
        [...persisted, ...seed].forEach(t => {
            if (t && t.id) byId.set(t.id, t);
        });
        this._localTrips = Array.from(byId.values()).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
    },

    async saveTrip(userId, tripData) {
        this._ensureInitialized(userId);
        const data = {
            ...tripData,
            userId,
            status: tripData.status || 'planned',
            createdAt: new Date().toISOString()
        };
        if (!IS_DEMO_MODE) {
            try {
                const newRef = push(ref(rtdb, `users/${userId}/trips`));
                data.id = newRef.key;
                await set(newRef, data);
            } catch (e) {
                data.id = 'local_' + Date.now();
                console.warn('RTDB offline — saved locally');
            }
        } else {
            data.id = 'local_' + Date.now();
        }
        this._localTrips.unshift(data);
        this._writeToStorage(userId, this._localTrips);
        return data;
    },

    async getTrips(userId) {
        this._ensureInitialized(userId);
        if (IS_DEMO_MODE) return this._localTrips;
        try {
            const snap = await get(ref(rtdb, `users/${userId}/trips`));
            if (!snap.exists()) return this._localTrips;
            const trips = Object.entries(snap.val())
                .map(([id, t]) => ({ id, ...t }))
                .sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
            this._localTrips = trips;
            this._writeToStorage(userId, this._localTrips);
            return trips;
        } catch (e) {
            console.warn('RTDB offline — using local trips');
            return this._localTrips;
        }
    },

    async updateTrip(userId, tripId, updates) {
        this._ensureInitialized(userId);
        if (!tripId) throw new Error('tripId required');
        if (!IS_DEMO_MODE) {
            try {
                await update(ref(rtdb, `users/${userId}/trips/${tripId}`), updates);
            } catch (e) {
                console.warn('RTDB offline — updating locally');
            }
        }
        const idx = this._localTrips.findIndex(t => t.id === tripId);
        if (idx >= 0) {
            this._localTrips[idx] = { ...this._localTrips[idx], ...updates };
        }
        this._localTrips.sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
        this._writeToStorage(userId, this._localTrips);
        return this._localTrips.find(t => t.id === tripId) || null;
    },

    async deleteTrip(userId, tripId) {
        this._ensureInitialized(userId);
        try {
            await remove(ref(rtdb, `users/${userId}/trips/${tripId}`));
        } catch (e) { console.warn('RTDB offline'); }
        this._localTrips = this._localTrips.filter(t => t.id !== tripId);
        this._writeToStorage(userId, this._localTrips);
    },

    // Generate demo trips for display
    getDemoTrips() {
        return [
            { id: 'demo_1', source: 'Kochi', destination: 'Trivandrum', distanceKm: 210, durationMin: 255, batteryStartPercent: 68, batteryEndPercent: 14, energyNeededKwh: 6.56, estimatedCost: 79, routeType: 'ev_friendly', status: 'completed', vehicleName: 'Ather 450X', createdAt: '2026-04-06T08:30:00Z' },
            { id: 'demo_2', source: 'Bengaluru', destination: 'Mysuru', distanceKm: 150, durationMin: 180, batteryStartPercent: 90, batteryEndPercent: 35, energyNeededKwh: 18.75, estimatedCost: 244, routeType: 'fastest', status: 'completed', vehicleName: 'Tata Nexon EV Max', createdAt: '2026-04-05T14:15:00Z' },
            { id: 'demo_3', source: 'Delhi', destination: 'Agra', distanceKm: 230, durationMin: 240, batteryStartPercent: 100, batteryEndPercent: 22, energyNeededKwh: 28.75, estimatedCost: 403, routeType: 'fastest', status: 'completed', vehicleName: 'MG ZS EV', createdAt: '2026-04-04T06:00:00Z' },
            { id: 'demo_4', source: 'Mumbai', destination: 'Pune', distanceKm: 149, durationMin: 165, batteryStartPercent: 85, batteryEndPercent: 40, energyNeededKwh: 19.87, estimatedCost: 278, routeType: 'eco_friendly', status: 'completed', vehicleName: 'Hyundai Kona Electric', createdAt: '2026-04-03T10:00:00Z' },
            { id: 'demo_5', source: 'Chennai', destination: 'Pondicherry', distanceKm: 155, durationMin: 180, batteryStartPercent: 95, batteryEndPercent: 45, energyNeededKwh: 19.38, estimatedCost: 232, routeType: 'fastest', status: 'planned', vehicleName: 'Tata Nexon EV', createdAt: '2026-04-08T09:00:00Z' },
            { id: 'demo_6', source: 'Hyderabad', destination: 'Warangal', distanceKm: 150, durationMin: 165, batteryStartPercent: 100, batteryEndPercent: 52, energyNeededKwh: 21.43, estimatedCost: 279, routeType: 'fastest', status: 'planned', vehicleName: 'Mahindra XUV400', createdAt: '2026-04-09T07:00:00Z' }
        ];
    }
};

// ============================================================
// BILLING SERVICE (Formulas from Markdown Section 18)
// ============================================================
export const BillingService = {

    /**
     * Energy Needed (kWh) = Distance (km) / Efficiency (km per kWh)
     */
    calculateEnergyNeeded(distanceKm, efficiencyKmPerKwh) {
        if (!efficiencyKmPerKwh || efficiencyKmPerKwh <= 0) return 0;
        return parseFloat((distanceKm / efficiencyKmPerKwh).toFixed(2));
    },

    /**
     * Remaining Range (km) = (Battery % / 100) × Full Range (km)
     */
    calculateRemainingRange(batteryPercent, fullRangeKm) {
        return parseFloat(((batteryPercent / 100) * fullRangeKm).toFixed(2));
    },

    /**
     * Reachability: If Remaining Range >= Route Distance → Reachable
     */
    checkReachability(remainingRangeKm, routeDistanceKm) {
        return remainingRangeKm >= routeDistanceKm;
    },

    /**
     * Charging Cost = Energy Needed × Unit Rate
     */
    calculateChargingCost(energyNeededKwh, unitRate) {
        return parseFloat((energyNeededKwh * unitRate).toFixed(2));
    },

    /**
     * Total Bill = Charging Cost + Service Fee
     */
    generateBill(energyNeededKwh, unitRate, serviceFee = 10) {
        const chargingCost = this.calculateChargingCost(energyNeededKwh, unitRate);
        const totalAmount = parseFloat((chargingCost + serviceFee).toFixed(2));
        const invoiceNumber = `VR-${new Date().getFullYear()}-${String(Math.floor(Math.random() * 9999)).padStart(4, '0')}`;
        return {
            energyUsedKwh: energyNeededKwh,
            unitRate,
            chargingCost,
            serviceFee,
            totalAmount,
            invoiceNumber,
            createdAt: new Date().toISOString()
        };
    },

    /**
     * EV vs Fuel Comparison
     * Fuel Cost = Distance / Mileage × Fuel Price
     */
    compareFuelCost(distanceKm, evCost, petrolMileage = 15, dieselMileage = 20, petrolPrice = 105, dieselPrice = 92) {
        const petrolCost = parseFloat(((distanceKm / petrolMileage) * petrolPrice).toFixed(2));
        const dieselCost = parseFloat(((distanceKm / dieselMileage) * dieselPrice).toFixed(2));
        return {
            evCost,
            petrolCost,
            dieselCost,
            savingsVsPetrol: parseFloat((petrolCost - evCost).toFixed(2)),
            savingsVsDiesel: parseFloat((dieselCost - evCost).toFixed(2)),
            savingsPercentVsPetrol: parseFloat(((1 - evCost / petrolCost) * 100).toFixed(1)),
            savingsPercentVsDiesel: parseFloat(((1 - evCost / dieselCost) * 100).toFixed(1))
        };
    },

    /**
     * CO2 Saved (kg) ≈ Distance × 0.12 (avg gas vehicle emission) - Distance × 0.02 (EV grid emission)
     */
    calculateCO2Saved(distanceKm) {
        return parseFloat((distanceKm * 0.10).toFixed(1)); // Net saving ~100g/km
    },

    /**
     * Calculate battery end percent
     */
    calculateBatteryEnd(batteryStartPercent, energyNeededKwh, batteryCapacityKwh) {
        const percentUsed = (energyNeededKwh / batteryCapacityKwh) * 100;
        return Math.max(0, parseFloat((batteryStartPercent - percentUsed).toFixed(1)));
    }
};

// ============================================================
// STATION SERVICE
// ============================================================
export const StationService = {
    getAllStations() {
        return CHARGING_STATIONS;
    },

    getStationsByCity(city) {
        return CHARGING_STATIONS.filter(s => s.city.toLowerCase() === city.toLowerCase());
    },

    getStationsByState(state) {
        return CHARGING_STATIONS.filter(s => s.state.toLowerCase() === state.toLowerCase());
    },

    getStationsByType(type) {
        return CHARGING_STATIONS.filter(s => s.stationType.toLowerCase().includes(type.toLowerCase()));
    },

    getNearestStations(lat, lng, maxCount = 5) {
        const withDist = CHARGING_STATIONS.map(s => ({
            ...s,
            distance: Math.sqrt(Math.pow(s.lat - lat, 2) + Math.pow(s.lng - lng, 2)) * 111 // Approx km
        }));
        return withDist.sort((a, b) => a.distance - b.distance).slice(0, maxCount);
    },

    filterStations(filters = {}) {
        let stations = [...CHARGING_STATIONS];
        if (filters.city) stations = stations.filter(s => s.city.toLowerCase() === filters.city.toLowerCase());
        if (filters.state) stations = stations.filter(s => s.state.toLowerCase() === filters.state.toLowerCase());
        if (filters.type) stations = stations.filter(s => s.stationType.toLowerCase().includes(filters.type.toLowerCase()));
        if (filters.connector) stations = stations.filter(s => s.connectorTypes.some(c => c.toLowerCase().includes(filters.connector.toLowerCase())));
        if (filters.swap) stations = stations.filter(s => s.isBatterySwapAvailable);
        return stations;
    }
};

// ============================================================
// VOICE SERVICE (Web Speech API)
// ============================================================
export const VoiceService = {
    recognition: null,
    isListening: false,

    init() {
        const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
        if (!SpeechRecognition) {
            console.warn('Speech Recognition not supported in this browser');
            return false;
        }
        this.recognition = new SpeechRecognition();
        this.recognition.lang = 'en-IN';
        this.recognition.interimResults = false;
        this.recognition.maxAlternatives = 1;
        return true;
    },

    start(onResult, onError, onEnd) {
        if (!this.recognition) {
            if (onError) onError('Speech recognition not supported');
            return;
        }
        this.recognition.onresult = (event) => {
            const transcript = event.results[0][0].transcript;
            this.isListening = false;
            if (onResult) onResult(transcript);
        };
        this.recognition.onerror = (event) => {
            this.isListening = false;
            if (onError) onError(event.error);
        };
        this.recognition.onend = () => {
            this.isListening = false;
            if (onEnd) onEnd();
        };
        this.isListening = true;
        this.recognition.start();
    },

    stop() {
        if (this.recognition && this.isListening) {
            this.recognition.stop();
            this.isListening = false;
        }
    },

    /**
     * Parse voice commands like "Plan trip from Kochi to Trivandrum"
     */
    parseCommand(transcript) {
        const lower = transcript.toLowerCase();
        // Pattern: "plan trip from X to Y"
        const tripMatch = lower.match(/(?:plan|route|trip|go|drive|navigate)\s+(?:from\s+)?(.+?)(?:\s+to\s+)(.+)/);
        if (tripMatch) {
            return { type: 'trip', source: tripMatch[1].trim(), destination: tripMatch[2].trim() };
        }
        // Pattern: "find charging stations near/in X"
        const stationMatch = lower.match(/(?:find|show|search|locate)\s+(?:charging\s+)?(?:stations?|chargers?)\s+(?:near|in|at)\s+(.+)/);
        if (stationMatch) {
            return { type: 'station_search', location: stationMatch[1].trim() };
        }
        // General text (treat as location)
        return { type: 'text', value: transcript.trim() };
    }
};

// ============================================================
// UTILITY: Toast Notification
// ============================================================
export function showToast(message, type = 'info', duration = 3500) {
    const existing = document.querySelector('.vr-toast');
    if (existing) existing.remove();

    const colors = {
        info: 'background: linear-gradient(135deg, #004ac6, #2563eb); color: white;',
        success: 'background: linear-gradient(135deg, #006c49, #4edea3); color: white;',
        error: 'background: linear-gradient(135deg, #ba1a1a, #ff6b6b); color: white;',
        warning: 'background: linear-gradient(135deg, #b45309, #f59e0b); color: white;'
    };

    const toast = document.createElement('div');
    toast.className = 'vr-toast';
    toast.style.cssText = `
        position: fixed; top: 24px; right: 24px; z-index: 10000;
        padding: 16px 24px; border-radius: 16px; font-family: Inter, sans-serif;
        font-size: 14px; font-weight: 600; min-width: 280px;
        box-shadow: 0 12px 40px rgba(0,0,0,0.15);
        ${colors[type] || colors.info}
        transform: translateY(-20px); opacity: 0;
        transition: all 0.3s ease;
    `;
    toast.textContent = message;
    document.body.appendChild(toast);
    requestAnimationFrame(() => {
        toast.style.transform = 'translateY(0)';
        toast.style.opacity = '1';
    });
    setTimeout(() => {
        toast.style.transform = 'translateY(-20px)';
        toast.style.opacity = '0';
        setTimeout(() => toast.remove(), 300);
    }, duration);
}

// ============================================================
// UTILITY: Format Currency
// ============================================================
export function formatINR(amount) {
    return '₹' + parseFloat(amount).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

// ============================================================
// UTILITY: Format Date
// ============================================================
export function formatDate(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-IN', { year: 'numeric', month: 'short', day: 'numeric' });
}

export function formatTime(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit', hour12: true });
}

// ============================================================
// UTILITY: Relative Page Paths
// ============================================================
export const PAGES = {
    auth: '/app/authentication/code.html',
    dashboard: '/app/main_dashboard/code.html',
    analytics: '/app/analytics_dashboard/code.html',
    history: '/app/trip_history/code.html',
    settings: '/app/settings/code.html',
    voltpath: '/app/volt_path/code.html'
};

