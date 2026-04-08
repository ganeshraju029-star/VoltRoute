// ============================================================
// VoltRoute — Firebase Configuration (Realtime Database)
// ============================================================

import { initializeApp } from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js';
import {
    getAuth, onAuthStateChanged, signInWithEmailAndPassword,
    createUserWithEmailAndPassword, signInWithPopup, GoogleAuthProvider,
    signOut, sendPasswordResetEmail, sendEmailVerification
} from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-auth.js';
import {
    getDatabase, ref, set, get, push, update, remove,
    onValue, off, query as dbQuery, orderByChild, limitToLast, equalTo
} from 'https://www.gstatic.com/firebasejs/10.12.0/firebase-database.js';

const firebaseConfig = {
    apiKey: "REPLACE_WITH_WEB_API_KEY",
    authDomain: "voltroute-e972a.firebaseapp.com",
    projectId: "voltroute-e972a",
    databaseURL: "https://voltroute-e972a-default-rtdb.firebaseio.com",
    storageBucket: "voltroute-e972a.appspot.com",
    messagingSenderId: "107170684429217676919",
    appId: "REPLACE_WITH_APP_ID"
};

// Detect demo/placeholder mode
const IS_DEMO_MODE =
    firebaseConfig.apiKey === 'REPLACE_WITH_WEB_API_KEY' ||
    firebaseConfig.apiKey.includes('DemoKey') ||
    firebaseConfig.apiKey.includes('ReplaceMeWith');

// Auto-set demo user when in demo mode
if (IS_DEMO_MODE && !localStorage.getItem('vr_demo_user')) {
    localStorage.setItem('vr_demo_user', JSON.stringify({
        name: 'Demo User',
        email: 'demo@voltroute.io',
        uid: 'demo_uid_001',
        photoURL: '',
        role: 'user',
        preferredState: 'Kerala'
    }));
}

let app, auth, db, rtdb, googleProvider;
try {
    app = initializeApp(firebaseConfig);
    auth = getAuth(app);
    rtdb = getDatabase(app);
    googleProvider = new GoogleAuthProvider();
    // db kept as alias for rtdb for backward compat
    db = rtdb;
} catch (e) {
    console.warn('Firebase initialization failed (demo mode):', e.message);
    auth = {};
    rtdb = null;
    db = null;
    googleProvider = {};
}

export {
    app, auth, db, rtdb, googleProvider, IS_DEMO_MODE,
    // Auth methods
    onAuthStateChanged, signInWithEmailAndPassword, createUserWithEmailAndPassword,
    signInWithPopup, signOut, sendPasswordResetEmail, sendEmailVerification,
    GoogleAuthProvider,
    // Realtime Database methods
    ref, set, get, push, update, remove, onValue, off,
    dbQuery, orderByChild, limitToLast, equalTo
};
