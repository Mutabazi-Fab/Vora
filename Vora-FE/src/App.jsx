import React, { useState, useEffect, useRef } from 'react';
import { 
  MapPin, Navigation, User, ShieldAlert, DollarSign, Calendar, LogOut, 
  Plus, Trash2, Star, Award, UploadCloud, ShieldCheck, Car, CheckCircle2, 
  Compass, AlertTriangle, Lock, LogIn, UserPlus, Home, Clock
} from 'lucide-react';
import './App.css';

function App() {
  // App States
  const [currentUser, setCurrentUser] = useState(null);
  const [activeTab, setActiveTab] = useState('dashboard'); // 'dashboard', 'schedule', 'referrals', 'admin'
  const [roleMode, setRoleMode] = useState('PASSENGER'); // 'PASSENGER' or 'DRIVER'
  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  // Auth States
  const [isRegistering, setIsRegistering] = useState(false);
  const [authForm, setAuthForm] = useState({
    name: '', email: '', phoneNumber: '', password: '', role: 'PASSENGER', 
    driverType: 'CASUAL', vehicleType: 'MOTO', referredByCode: ''
  });

  // Booking States
  const [bookingForm, setBookingForm] = useState({
    pickup: '',
    pickupLat: -1.9360,
    pickupLon: 30.1260,
    destination: '',
    destinationLat: -1.9441,
    destinationLon: 30.0889,
    requestedVehicleType: 'MOTO',
    paymentMethod: 'MTN_MOMO'
  });
  const [calculatedFare, setCalculatedFare] = useState(null);
  const [estimatedDuration, setEstimatedDuration] = useState(null);

  // Active Trip State (shared or polled)
  const [activeTrip, setActiveTrip] = useState(null);
  const [driverLocation, setDriverLocation] = useState(null);
  const [passengerRating, setPassengerRating] = useState(5);
  const [passengerReview, setPassengerReview] = useState('');
  const [tripPollingId, setTripPollingId] = useState(null);

  // Driver states
  const [driverProfile, setDriverProfile] = useState(null);
  const [driverSchedules, setDriverSchedules] = useState([]);
  const [newSchedule, setNewSchedule] = useState({ dayOfWeek: 'MONDAY', startTime: '08:00', endTime: '12:00' });

  // Document Upload state
  const [docsForm, setDocsForm] = useState({
    nationalIdUrl: '', licenseUrl: '', insuranceUrl: '', registrationUrl: '',
    selfieUrl: '', vehiclePhotosUrl: '', ownerPhoneNumber: '',
    ownerApprovalType: 'SIGNED_LETTER', signedAuthorizationUrl: ''
  });

  // Density Zones counts
  const [zones, setZones] = useState([]);

  // Canvas map reference
  const canvasRef = useRef(null);

  // Fetch current user details & logs periodically
  const fetchUserData = async (userId) => {
    try {
      const res = await fetch(`/api/auth/users/${userId}`);
      if (res.ok) {
        const data = await res.json();
        setCurrentUser(data);
        setRoleMode(data.activeMode);
        if (data.driverProfile) {
          setDriverProfile(data.driverProfile);
        }
      }
    } catch (err) {
      console.error("Error fetching user data", err);
    }
  };

  // Poll active zones density
  const fetchZones = async () => {
    try {
      const res = await fetch('/api/zones/availability');
      if (res.ok) {
        const data = await res.json();
        setZones(data);
      }
    } catch (err) {
      console.error("Error fetching zones", err);
    }
  };

  useEffect(() => {
    fetchZones();
    const interval = setInterval(fetchZones, 10000);
    return () => clearInterval(interval);
  }, []);

  // Auto-dismiss alert notifications after 4.5s
  useEffect(() => {
    if (successMsg) {
      const timer = setTimeout(() => setSuccessMsg(''), 4500);
      return () => clearTimeout(timer);
    }
  }, [successMsg]);

  useEffect(() => {
    if (errorMsg) {
      const timer = setTimeout(() => setErrorMsg(''), 4500);
      return () => clearTimeout(timer);
    }
  }, [errorMsg]);

  useEffect(() => {
    if (currentUser) {
      const timer = setInterval(() => {
        fetchUserData(currentUser.id);
        if (roleMode === 'DRIVER') {
          fetchSchedules();
        }
      }, 4000);
      return () => clearInterval(timer);
    }
  }, [currentUser, roleMode]);

  // Load schedules
  const fetchSchedules = async () => {
    if (!currentUser) return;
    try {
      const res = await fetch(`/api/schedules/drivers/${currentUser.id}`);
      if (res.ok) {
        const data = await res.json();
        setDriverSchedules(data);
      }
    } catch (err) {
      console.error(err);
    }
  };

  // Calculate fare dynamically
  useEffect(() => {
    const latDiff = bookingForm.destinationLat - bookingForm.pickupLat;
    const lonDiff = bookingForm.destinationLon - bookingForm.pickupLon;
    const distanceKm = Math.sqrt(latDiff * latDiff + lonDiff * lonDiff) * 111.0; 
    
    const baseFare = bookingForm.requestedVehicleType === 'CAR' ? 1000 : 400;
    const perKm = bookingForm.requestedVehicleType === 'CAR' ? 500 : 200;
    const perMin = bookingForm.requestedVehicleType === 'CAR' ? 50 : 20;
    const estMinutes = distanceKm * 2.0;

    const rawFare = baseFare + (distanceKm * perKm) + (estMinutes * perMin);
    const finalFare = Math.round(rawFare / 100) * 100;

    setCalculatedFare(finalFare < baseFare ? baseFare : finalFare);
    setEstimatedDuration(Math.round(estMinutes));
  }, [bookingForm.pickup, bookingForm.requestedVehicleType]);

  // Map coordinates animation (Canvas Drawing)
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let animationFrameId;

    // Map Coordinates
    const points = {
      "Kimironko Market": { x: 120, y: 100 },
      "Kigali Heights": { x: 450, y: 220 },
      "Downtown Kigali": { x: 260, y: 320 }
    };

    const drawMap = () => {
      ctx.clearRect(0, 0, canvas.width, canvas.height);

      // Grid helper lines (Sleek tech grid style)
      ctx.strokeStyle = 'rgba(142, 182, 155, 0.15)';
      ctx.lineWidth = 1;
      for (let i = 0; i < canvas.width; i += 40) {
        ctx.beginPath();
        ctx.moveTo(i, 0);
        ctx.lineTo(i, canvas.height);
        ctx.stroke();
      }
      for (let j = 0; j < canvas.height; j += 40) {
        ctx.beginPath();
        ctx.moveTo(0, j);
        ctx.lineTo(canvas.width, j);
        ctx.stroke();
      }

      // Draw Kigali streets lines
      ctx.strokeStyle = '#cbe4d3';
      ctx.lineWidth = 6;
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';
      ctx.beginPath();
      ctx.moveTo(points["Kimironko Market"].x, points["Kimironko Market"].y);
      ctx.lineTo(points["Kigali Heights"].x, points["Kigali Heights"].y);
      ctx.lineTo(points["Downtown Kigali"].x, points["Downtown Kigali"].y);
      ctx.lineTo(points["Kimironko Market"].x, points["Kimironko Market"].y);
      ctx.stroke();

      // Draw secondary route connection
      ctx.strokeStyle = '#e6f3eb';
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.moveTo(points["Kigali Heights"].x, points["Kigali Heights"].y);
      ctx.lineTo(points["Kigali Heights"].x - 100, points["Kigali Heights"].y + 80);
      ctx.lineTo(points["Downtown Kigali"].x, points["Downtown Kigali"].y);
      ctx.stroke();

      // Draw landmark circles
      Object.keys(points).forEach(key => {
        ctx.fillStyle = '#ffffff';
        ctx.beginPath();
        ctx.arc(points[key].x, points[key].y, 14, 0, 2 * Math.PI);
        ctx.fill();
        ctx.strokeStyle = '#163832';
        ctx.lineWidth = 1.5;
        ctx.stroke();

        ctx.fillStyle = '#163832';
        ctx.font = 'bold 11px Outfit';
        ctx.fillText(key, points[key].x - 45, points[key].y - 20);
      });

      // Draw active ride path markers
      if (activeTrip) {
        const startPoint = points[bookingForm.pickup] || points["Kimironko Market"];
        const endPoint = points[bookingForm.destination] || points["Kigali Heights"];

        // Pickup Marker (Green Pin)
        ctx.fillStyle = '#4ade80';
        ctx.beginPath();
        ctx.arc(startPoint.x, startPoint.y, 8, 0, 2 * Math.PI);
        ctx.fill();

        // Destination Marker (Red Pin)
        ctx.fillStyle = '#e63946';
        ctx.beginPath();
        ctx.arc(endPoint.x, endPoint.y, 8, 0, 2 * Math.PI);
        ctx.fill();

        // Animated Driver Position Marker
        if (driverLocation) {
          ctx.fillStyle = '#3e8e57';
          ctx.beginPath();
          ctx.arc(driverLocation.x, driverLocation.y, 12, 0, 2 * Math.PI);
          ctx.fill();
          ctx.strokeStyle = '#ffffff';
          ctx.lineWidth = 2;
          ctx.stroke();

          // Symbol
          ctx.fillStyle = '#ffffff';
          ctx.font = '12px Inter';
          ctx.fillText(bookingForm.requestedVehicleType === 'CAR' ? '🚗' : '🏍️', driverLocation.x - 8, driverLocation.y + 4);
        }
      }

      animationFrameId = requestAnimationFrame(drawMap);
    };

    drawMap();
    return () => cancelAnimationFrame(animationFrameId);
  }, [activeTrip, driverLocation, bookingForm]);

  // Simulate Location Updates
  useEffect(() => {
    if (!activeTrip) {
      setDriverLocation(null);
      return;
    }

    const start = bookingForm.pickup === "Kigali Heights" ? { x: 450, y: 220 } : { x: 120, y: 100 };
    const end = bookingForm.destination === "Kigali Heights" ? { x: 450, y: 220 } : { x: 260, y: 320 };

    let step = 0;
    const totalSteps = 100;

    const interval = setInterval(() => {
      if (activeTrip.status === 'REQUESTED') {
        const approachX = start.x - 40 + (40 * step / totalSteps);
        const approachY = start.y - 30 + (30 * step / totalSteps);
        setDriverLocation({ x: approachX, y: approachY });
      } else if (activeTrip.status === 'ACCEPTED' || activeTrip.status === 'ARRIVED') {
        setDriverLocation(start);
      } else if (activeTrip.status === 'IN_PROGRESS') {
        const pathX = start.x + ((end.x - start.x) * step / totalSteps);
        const pathY = start.y + ((end.y - start.y) * step / totalSteps);
        setDriverLocation({ x: pathX, y: pathY });
      }

      step += 2;
      if (step > totalSteps) {
        step = 0;
      }
    }, 200);

    return () => clearInterval(interval);
  }, [activeTrip]);

  // Auth Submit
  const handleAuthSubmit = async (e) => {
    e.preventDefault();
    setErrorMsg('');
    setSuccessMsg('');
    const endpoint = isRegistering ? '/api/auth/register' : '/api/auth/login';
    const body = isRegistering 
      ? { 
          name: authForm.name, email: authForm.email, phoneNumber: authForm.phoneNumber, 
          password: authForm.password, role: authForm.role, driverType: authForm.driverType, 
          vehicleType: authForm.vehicleType, referredByCode: authForm.referredByCode 
        }
      : { email: authForm.email, password: authForm.password };

    try {
      const res = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
      });
      const data = await res.json();
      if (!res.ok) {
        setErrorMsg(data.message || "Authentication failed. Check your inputs.");
      } else {
        if (isRegistering) {
          setIsRegistering(false);
          setSuccessMsg("Registration successful! Please login.");
        } else {
          setCurrentUser(data);
          setRoleMode(data.activeMode);
          fetchUserData(data.id);
        }
      }
    } catch (err) {
      setErrorMsg("Failed to connect to Vora backend server.");
    }
  };

  // Switch Mode Toggle
  const handleRoleToggle = async (targetMode) => {
    if (!currentUser) return;
    setErrorMsg('');
    try {
      const res = await fetch(`/api/auth/users/${currentUser.id}/switch-mode?mode=${targetMode}`, {
        method: 'POST'
      });
      if (res.ok) {
        const updated = await res.json();
        setCurrentUser(updated);
        setRoleMode(targetMode);
        setSuccessMsg(`Switched to ${targetMode} mode`);
      } else {
        const errorText = await res.text();
        setErrorMsg(errorText || `Could not switch to ${targetMode}. Ensure your profile is approved.`);
      }
    } catch (err) {
      setErrorMsg("Failed to switch role.");
    }
  };

  // Submit Driver Profile Docs
  const handleDocsSubmit = async (e) => {
    e.preventDefault();
    setErrorMsg('');
    setSuccessMsg('');
    try {
      const res = await fetch(`/api/drivers/${currentUser.id}/submit-docs`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(docsForm)
      });
      if (res.ok) {
        const data = await res.json();
        setDriverProfile(data);
        setSuccessMsg("Documents uploaded! Triggering AI pre-screening checks...");
        
        setTimeout(async () => {
          const aiRes = await fetch(`/api/drivers/profiles/${data.id}/ai-check`, { method: 'POST' });
          if (aiRes.ok) {
            const aiData = await aiRes.json();
            setDriverProfile(aiData);
            setSuccessMsg("AI pre-check complete. Awaiting owner approval or admin review.");
            fetchUserData(currentUser.id);
          }
        }, 2000);

      } else {
        setErrorMsg("Failed to submit verification files.");
      }
    } catch (err) {
      setErrorMsg("Network error.");
    }
  };

  const fillDemoDocs = () => {
    setDocsForm({
      nationalIdUrl: 'https://vora.rw/docs/id_fabrice.jpg',
      licenseUrl: 'https://vora.rw/docs/license_fabrice.jpg',
      insuranceUrl: 'https://vora.rw/docs/insurance_fabrice.jpg',
      registrationUrl: 'https://vora.rw/docs/registration_fabrice.jpg',
      selfieUrl: 'https://vora.rw/docs/selfie_fabrice.jpg',
      vehiclePhotosUrl: 'https://vora.rw/docs/moto_tvs.jpg',
      ownerPhoneNumber: '+250788333444',
      ownerApprovalType: 'OWNER_APP_CONFIRMATION',
      signedAuthorizationUrl: ''
    });
  };

  const simulateOwnerApproval = async () => {
    if (!driverProfile) return;
    try {
      const res = await fetch(`/api/drivers/profiles/${driverProfile.id}/owner-approve`, { method: 'POST' });
      if (res.ok) {
        const data = await res.json();
        setDriverProfile(data);
        setSuccessMsg("Vehicle owner confirmed permission! Awaiting final admin approval.");
        fetchUserData(currentUser.id);
      }
    } catch (err) {
      setErrorMsg("Failed owner approval simulation.");
    }
  };

  const handleAdminApproval = async (profileId, approve) => {
    try {
      const res = await fetch(`/api/drivers/profiles/${profileId}/admin-approve?approve=${approve}`, { method: 'POST' });
      if (res.ok) {
        setSuccessMsg(approve ? "Driver approved!" : "Driver profile rejected.");
        if (driverProfile && driverProfile.id === profileId) {
          fetchUserData(currentUser.id);
        }
      }
    } catch (err) {
      setErrorMsg("Failed to submit admin decision.");
    }
  };

  // Schedule Grid Operations
  const handleAddSchedule = async (e) => {
    e.preventDefault();
    setErrorMsg('');
    try {
      const res = await fetch(`/api/schedules/drivers/${currentUser.id}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(newSchedule)
      });
      if (res.ok) {
        setSuccessMsg("Schedule hour block created successfully!");
        fetchSchedules();
      } else {
        const txt = await res.text();
        setErrorMsg(txt);
      }
    } catch (err) {
      setErrorMsg("Failed to create schedule.");
    }
  };

  const handleDeleteSchedule = async (id) => {
    try {
      const res = await fetch(`/api/schedules/${id}`, { method: 'DELETE' });
      if (res.ok) {
        setSuccessMsg("Schedule hour deleted.");
        fetchSchedules();
      }
    } catch (err) {
      setErrorMsg("Failed to delete schedule.");
    }
  };

  // Toggle Driver online offline
  const toggleOnlineState = async (isOnline) => {
    try {
      const res = await fetch(`/api/auth/drivers/${currentUser.id}/online?isOnline=${isOnline}`, { method: 'POST' });
      if (res.ok) {
        fetchUserData(currentUser.id);
        setSuccessMsg(isOnline ? "You are online and waiting for passengers!" : "You are offline.");
      }
    } catch (err) {
      setErrorMsg("Failed to toggle online status.");
    }
  };

  // Trip operations
  const handleRequestRide = async () => {
    setErrorMsg('');
    setSuccessMsg('');
    try {
      const res = await fetch('/api/trips/request', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          passengerId: currentUser.id,
          pickupLatitude: bookingForm.pickupLat,
          pickupLongitude: bookingForm.pickupLon,
          pickupAddress: bookingForm.pickup,
          destinationLatitude: bookingForm.destinationLat,
          destinationLongitude: bookingForm.destinationLon,
          destinationAddress: bookingForm.destination,
          paymentMethod: bookingForm.paymentMethod,
          requestedVehicleType: bookingForm.requestedVehicleType
        })
      });
      const data = await res.json();
      if (!res.ok) {
        setErrorMsg(data || "No available drivers in this zone.");
      } else {
        setActiveTrip(data);
        setSuccessMsg("Ride requested! Proximity matching matched you with a driver.");
        startTripPolling(data.id);
      }
    } catch (err) {
      setErrorMsg("Failed to request trip.");
    }
  };

  const startTripPolling = (tripId) => {
    const pId = setInterval(async () => {
      const res = await fetch(`/api/trips/${tripId}`);
      if (res.ok) {
        const data = await res.json();
        setActiveTrip(data);
        if (data.status === 'COMPLETED' || data.status === 'CANCELLED') {
          clearInterval(pId);
        }
      }
    }, 2500);
    setTripPollingId(pId);
  };

  useEffect(() => {
    return () => {
      if (tripPollingId) clearInterval(tripPollingId);
    };
  }, [tripPollingId]);

  const handleTripAction = async (action) => {
    if (!activeTrip) return;
    try {
      let res;
      if (action === 'accept') {
        res = await fetch(`/api/trips/${activeTrip.id}/accept?driverId=${currentUser.id}`, { method: 'POST' });
      } else {
        res = await fetch(`/api/trips/${activeTrip.id}/${action}`, { method: 'POST' });
      }

      if (res.ok) {
        const updated = await res.json();
        setActiveTrip(updated);
        setSuccessMsg(`Trip status updated: ${updated.status}`);
      }
    } catch (err) {
      setErrorMsg("Failed to update trip status.");
    }
  };

  const handleSOS = async () => {
    if (!activeTrip) return;
    try {
      const res = await fetch(`/api/trips/${activeTrip.id}/emergency`, { method: 'POST' });
      if (res.ok) {
        setSuccessMsg("🚨 SOS EMERGENCY BEACON ACTIVATED. Local Kigali police alerted!");
      }
    } catch (err) {
      setErrorMsg("Failed to trigger SOS.");
    }
  };

  const handleSubmitRating = async () => {
    if (!activeTrip) return;
    const targetEndpoint = roleMode === 'PASSENGER' ? 'driver' : 'passenger';
    try {
      const res = await fetch(`/api/trips/${activeTrip.id}/rate/${targetEndpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ rating: passengerRating, review: passengerReview })
      });
      if (res.ok) {
        setSuccessMsg("Thank you for your rating!");
        setActiveTrip(null);
        setPassengerReview('');
        fetchUserData(currentUser.id);
      }
    } catch (err) {
      setErrorMsg("Failed to submit rating.");
    }
  };

  const handleLogout = () => {
    setCurrentUser(null);
    setActiveTrip(null);
    setDriverProfile(null);
    setDriverSchedules([]);
    setSuccessMsg("Logged out successfully.");
  };

  return (
    <div className="app-layout">
      {/* Header */}
      <header className="app-header">
        <div className="logo-section">
          <Car size={26} className="online-dot" style={{ backgroundColor: 'transparent' }} />
          <h1>Vora</h1>
        </div>
        {currentUser && (
          <div className="credits-badge">
            <Award size={16} />
            <span>{currentUser.rideCredits.toLocaleString()} RWF</span>
          </div>
        )}
      </header>

      {/* Global Alert Banners (Logged Out Only) */}
      {!currentUser && errorMsg && <div className="badge badge-rejected" style={{ margin: '1rem 2rem 0 2rem', textAlign: 'center' }}>{errorMsg}</div>}
      {!currentUser && successMsg && <div className="badge badge-approved" style={{ margin: '1rem 2rem 0 2rem', textAlign: 'center' }}>{successMsg}</div>}

      {/* Logged Out View */}
      {!currentUser ? (
        <div className="app-content" style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', minHeight: '80vh' }}>
          <div className="glass-card" style={{ width: '100%', maxWidth: '450px' }}>
            <div className="card-title">
              {isRegistering ? <UserPlus size={18} /> : <LogIn size={18} />}
              <span>{isRegistering ? "Join Rwanda's Largest P2P Mobility" : "Sign In to Vora"}</span>
            </div>
            <form onSubmit={handleAuthSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
              {isRegistering && (
                <div className="form-group">
                  <label>Name</label>
                  <input 
                    type="text" className="input-field" required
                    value={authForm.name} onChange={e => setAuthForm({...authForm, name: e.target.value})}
                  />
                </div>
              )}
              <div className="form-group">
                <label>Email Address</label>
                <input 
                  type="email" className="input-field" required
                  value={authForm.email} onChange={e => setAuthForm({...authForm, email: e.target.value})}
                />
              </div>
              {isRegistering && (
                <div className="form-group">
                  <label>Phone Number</label>
                  <input 
                    type="tel" className="input-field" required placeholder="+25078..."
                    value={authForm.phoneNumber} onChange={e => setAuthForm({...authForm, phoneNumber: e.target.value})}
                  />
                </div>
              )}
              <div className="form-group">
                <label>Password</label>
                <input 
                  type="password" className="input-field" required
                  value={authForm.password} onChange={e => setAuthForm({...authForm, password: e.target.value})}
                />
              </div>

              {isRegistering && (
                <>
                  <div className="form-group">
                    <label>SignUp Role</label>
                    <select 
                      className="input-field" 
                      value={authForm.role} onChange={e => setAuthForm({...authForm, role: e.target.value})}
                    >
                      <option value="PASSENGER">👤 Passenger</option>
                      <option value="DRIVER">🚗 Driver</option>
                    </select>
                  </div>

                  {authForm.role === 'DRIVER' && (
                    <div className="vehicle-grid" style={{ marginTop: '0.5rem' }}>
                      <div 
                        className={`vehicle-option ${authForm.vehicleType === 'MOTO' ? 'selected' : ''}`}
                        onClick={() => setAuthForm({...authForm, vehicleType: 'MOTO'})}
                      >
                        <span>🏍️ Moto Rider</span>
                      </div>
                      <div 
                        className={`vehicle-option ${authForm.vehicleType === 'CAR' ? 'selected' : ''}`}
                        onClick={() => setAuthForm({...authForm, vehicleType: 'CAR'})}
                      >
                        <span>🚗 Car Owner</span>
                      </div>
                    </div>
                  )}

                  <div className="form-group">
                    <label>Referral Code (Optional)</label>
                    <input 
                      type="text" className="input-field" placeholder="VORA-XXXX"
                      value={authForm.referredByCode} onChange={e => setAuthForm({...authForm, referredByCode: e.target.value})}
                    />
                  </div>
                </>
              )}

              <button type="submit" className="btn" style={{ marginTop: '1rem' }}>
                {isRegistering ? "Create Free Account" : "Access Platform"}
              </button>
            </form>

            <div style={{ textAlign: 'center', marginTop: '1rem', fontSize: '0.85rem' }}>
              <span style={{ color: 'var(--text-secondary)' }}>
                {isRegistering ? "Already have an account?" : "New to Vora?"}
              </span>{' '}
              <button 
                onClick={() => setIsRegistering(!isRegistering)} 
                style={{ background: 'transparent', border: 'none', color: 'var(--accent-emerald)', fontWeight: '700', cursor: 'pointer' }}
              >
                {isRegistering ? "Sign In" : "Sign Up"}
              </button>
            </div>
          </div>
        </div>
      ) : (
        /* Logged In Split Desktop Dashboard Layout */
        <div className="dashboard-container">
          {/* Navigation Menu */}
          <nav className="tab-container">
            <div className="nav-links" style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem', width: '100%' }}>
              <button 
                className={`tab-btn ${activeTab === 'dashboard' ? 'active' : ''}`}
                onClick={() => { setActiveTab('dashboard'); setErrorMsg(''); setSuccessMsg(''); }}
              >
                <Home size={16} />
                <span>Home</span>
              </button>

              {roleMode === 'PASSENGER' && (
                <button 
                  className={`tab-btn ${activeTab === 'book' ? 'active' : ''}`}
                  onClick={() => { setActiveTab('book'); setErrorMsg(''); setSuccessMsg(''); }}
                >
                  <MapPin size={16} />
                  <span>Book Ride</span>
                </button>
              )}

              {roleMode === 'PASSENGER' ? (
                <button 
                  className={`tab-btn ${activeTab === 'referrals' ? 'active' : ''}`}
                  onClick={() => { setActiveTab('referrals'); setErrorMsg(''); setSuccessMsg(''); }}
                >
                  <Award size={16} />
                  <span>Invites</span>
                </button>
              ) : (
                <button 
                  className={`tab-btn ${activeTab === 'schedule' ? 'active' : ''}`}
                  onClick={() => { setActiveTab('schedule'); setErrorMsg(''); setSuccessMsg(''); }}
                >
                  <Calendar size={16} />
                  <span>Hours</span>
                </button>
              )}

              <button 
                className={`tab-btn ${activeTab === 'profile' ? 'active' : ''}`}
                onClick={() => { setActiveTab('profile'); setErrorMsg(''); setSuccessMsg(''); }}
              >
                <User size={16} />
                <span>Profile</span>
              </button>

              <button 
                className={`tab-btn ${activeTab === 'admin' ? 'active' : ''}`}
                onClick={() => { setActiveTab('admin'); setErrorMsg(''); setSuccessMsg(''); }}
              >
                <ShieldCheck size={16} />
                <span>Admin</span>
              </button>
            </div>

            {/* Bottom Profile Footer Pill */}
            <div className="sidebar-profile-footer" onClick={() => setActiveTab('profile')}>
              <div className="profile-footer-avatar">
                {currentUser.name ? currentUser.name.charAt(0).toUpperCase() : 'U'}
              </div>
              <div className="profile-footer-details">
                <span className="profile-footer-name">{currentUser.name}</span>
                <span className="profile-footer-role">{roleMode === 'PASSENGER' ? 'Passenger' : 'Driver'}</span>
              </div>
            </div>
          </nav>

          <div className="app-content">
            {/* Global Alert Banners (Logged In) */}
            {errorMsg && <div className="badge badge-rejected" style={{ marginBottom: '1.25rem', textAlign: 'center', width: '100%' }}>{errorMsg}</div>}
            {successMsg && <div className="badge badge-approved" style={{ marginBottom: '1.25rem', textAlign: 'center', width: '100%' }}>{successMsg}</div>}
          
          {/* Left Column Sidebar */}
          <div className="sidebar-panel">
            <div style={{ padding: '0 0.5rem', marginBottom: '1.25rem' }}>
              <span style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>Welcome back,</span>
              <div style={{ fontWeight: '800', fontFamily: 'Outfit', fontSize: '1.6rem', color: 'var(--text-primary)', lineHeight: '1.2' }}>{currentUser.name}</div>
              <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginTop: '0.4rem', lineHeight: '1.4' }}>
                Your trusted peer-to-peer ride partner in Kigali. Connecting you to reliable local drivers and comfortable trips across the city.
              </p>
            </div>

            {/* Global User Profile Tab View */}
            {activeTab === 'profile' && (
              <div className="glass-card">
                <div className="card-title">
                  <User size={18} />
                  <span>User Profile</span>
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '0.8rem', fontSize: '0.9rem', marginBottom: '1.5rem' }}>
                  <div className="list-item" style={{ padding: '0.5rem 0' }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Full Name:</span>
                    <strong>{currentUser.name}</strong>
                  </div>
                  <div className="list-item" style={{ padding: '0.5rem 0' }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Email:</span>
                    <span>{currentUser.email}</span>
                  </div>
                  <div className="list-item" style={{ padding: '0.5rem 0' }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Phone:</span>
                    <span>{currentUser.phoneNumber}</span>
                  </div>
                  <div className="list-item" style={{ padding: '0.5rem 0' }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Referral Code:</span>
                    <strong style={{ color: 'var(--accent-emerald)' }}>{currentUser.referralCode}</strong>
                  </div>
                </div>

                {/* Mode Switching (Housed in Profile Section as requested) */}
                <div style={{ borderTop: '1px solid var(--border-light)', paddingTop: '1.25rem', marginBottom: '1.25rem' }}>
                  <span style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', display: 'block', marginBottom: '0.65rem', fontWeight: '700' }}>SWITCH MODE</span>
                  <div className="mode-toggle-pill" style={{ width: '100%' }}>
                    <button 
                      className={`mode-toggle-btn ${roleMode === 'PASSENGER' ? 'active' : ''}`}
                      style={{ flex: 1 }}
                      onClick={() => handleRoleToggle('PASSENGER')}
                    >
                      Passenger Mode
                    </button>
                    <button 
                      className={`mode-toggle-btn ${roleMode === 'DRIVER' ? 'active' : ''}`}
                      style={{ flex: 1 }}
                      onClick={() => handleRoleToggle('DRIVER')}
                    >
                      Driver Mode
                    </button>
                  </div>
                </div>

                <button onClick={handleLogout} className="btn btn-secondary btn-danger" style={{ width: '100%' }}>
                  <LogOut size={16} /> Sign Out of Platform
                </button>
              </div>
            )}

            {/* Forms Panel based on Mode */}
            {activeTab !== 'profile' && (roleMode === 'PASSENGER' ? (
              <>
                {/* Stats Banners Row (Home Dashboard Option) */}
                {activeTab === 'dashboard' && (
                  <>
                    <div className="stats-row" style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '1.5rem', marginBottom: '1.25rem', width: '100%' }}>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Rides Taken</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>18 Rides</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>All-time history on Vora</span>
                      </div>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Weekly Spending</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>12,600 RWF</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Past 7 days expenditures</span>
                      </div>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Monthly Spending</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>45,800 RWF</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Past 30 days expenditures</span>
                      </div>
                    </div>

                    {/* Recent Rides Activity Panel */}
                    <div className="glass-card" style={{ width: '100%', marginBottom: '1.25rem' }}>
                      <div className="card-title">
                        <Clock size={18} />
                        <span>Recent Rides Activity</span>
                      </div>
                      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                        <div className="list-item" style={{ padding: '0.75rem 0' }}>
                          <div>
                            <strong style={{ fontSize: '0.9rem' }}>Kimironko Market &rarr; Kigali Heights</strong>
                            <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Today, 9:24 AM • Moto Rider</div>
                          </div>
                          <span style={{ fontWeight: '700', color: 'var(--accent-emerald)' }}>1,400 RWF</span>
                        </div>
                        <div className="list-item" style={{ padding: '0.75rem 0' }}>
                          <div>
                            <strong style={{ fontSize: '0.9rem' }}>Kigali Heights &rarr; Downtown Kigali</strong>
                            <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Yesterday, 5:12 PM • Car Owner</div>
                          </div>
                          <span style={{ fontWeight: '700', color: 'var(--accent-emerald)' }}>2,800 RWF</span>
                        </div>
                      </div>
                      
                      {/* CTA to Book Another Ride */}
                      <button 
                        className="btn" 
                        style={{ width: '100%', marginTop: '1.25rem', padding: '0.85rem' }}
                        onClick={() => { setActiveTab('book'); setErrorMsg(''); setSuccessMsg(''); }}
                      >
                        <MapPin size={16} /> Book Another Ride
                      </button>
                    </div>
                  </>
                )}

                {activeTab === 'book' && (
                  !activeTrip ? (
                    <div className="glass-card">
                      <div className="card-title">
                        <Navigation size={18} />
                        <span>Request Ride</span>
                      </div>
                      
                      <div className="vehicle-grid">
                        <div 
                          className={`vehicle-option ${bookingForm.requestedVehicleType === 'MOTO' ? 'selected' : ''}`}
                          onClick={() => setBookingForm({...bookingForm, requestedVehicleType: 'MOTO'})}
                        >
                          <span>🏍️ Moto Rider</span>
                        </div>
                        <div 
                          className={`vehicle-option ${bookingForm.requestedVehicleType === 'CAR' ? 'selected' : ''}`}
                          onClick={() => setBookingForm({...bookingForm, requestedVehicleType: 'CAR'})}
                        >
                          <span>🚗 Car Owner</span>
                        </div>
                      </div>

                      <div className="form-group">
                        <label>Pickup Location</label>
                        <input 
                          type="text" className="input-field" required placeholder="e.g. Kimironko Market or KK 354 St"
                          value={bookingForm.pickup}
                          onChange={e => {
                            const val = e.target.value;
                            let lat = -1.9360, lon = 30.1260; // Kimironko defaults
                            if (val.toLowerCase().includes('height')) {
                              lat = -1.9441; lon = 30.0889;
                            } else if (val.toLowerCase().includes('town') || val.toLowerCase().includes('centre') || val.toLowerCase().includes('downtown')) {
                              lat = -1.9431; lon = 30.0592;
                            }
                            setBookingForm({...bookingForm, pickup: val, pickupLat: lat, pickupLon: lon});
                          }}
                        />
                      </div>

                      <div className="form-group">
                        <label>Destination Location</label>
                        <input 
                          type="text" className="input-field" required placeholder="e.g. Kigali Heights or KN 12 St"
                          value={bookingForm.destination}
                          onChange={e => {
                            const val = e.target.value;
                            let lat = -1.9441, lon = 30.0889; // Kigali Heights defaults
                            if (val.toLowerCase().includes('kimironko')) {
                              lat = -1.9360; lon = 30.1260;
                            } else if (val.toLowerCase().includes('town') || val.toLowerCase().includes('centre') || val.toLowerCase().includes('downtown')) {
                              lat = -1.9431; lon = 30.0592;
                            }
                            setBookingForm({...bookingForm, destination: val, destinationLat: lat, destinationLon: lon});
                          }}
                        />
                      </div>

                      <div className="form-group">
                        <label>Payment Method</label>
                        <select 
                          className="input-field"
                          value={bookingForm.paymentMethod}
                          onChange={e => setBookingForm({...bookingForm, paymentMethod: e.target.value})}
                        >
                          <option value="MTN_MOMO">MTN MoMo</option>
                          <option value="AIRTEL_MONEY">Airtel Money</option>
                          <option value="CASH">Cash</option>
                        </select>
                      </div>

                      {calculatedFare && (
                        <div style={{ display: 'flex', justifyContent: 'space-between', margin: '1rem 0', padding: '0.75rem', background: 'rgba(62,142,87,0.1)', borderRadius: '10px' }}>
                          <div>
                            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Estimated Fare</div>
                            <div style={{ fontSize: '1.25rem', fontWeight: '800', color: 'var(--accent-emerald)' }}>{calculatedFare.toLocaleString()} RWF</div>
                          </div>
                          <div style={{ textAlign: 'right' }}>
                            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Arrival Time</div>
                            <div style={{ fontSize: '1rem', fontWeight: '700' }}>~ {estimatedDuration} min</div>
                          </div>
                        </div>
                      )}

                      <button onClick={handleRequestRide} className="btn" style={{ width: '100%' }}>
                        Confirm Booking
                      </button>
                    </div>
                  ) : (
                    /* Active ride side panel */
                    <div className="glass-card" style={{ borderLeft: '4px solid var(--accent-emerald)' }}>
                      <div className="card-title">
                        <Compass className="spinner" size={16} />
                        <span>Ride Matched - {activeTrip.status}</span>
                      </div>
                      <div style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginBottom: '1.25rem' }}>
                        <div>Driver: <strong>{activeTrip.driverName || 'Matching...'}</strong></div>
                        <div>Vehicle Plate: <strong>{activeTrip.vehiclePlateNumber || 'N/A'}</strong></div>
                        <div style={{ color: 'var(--accent-emerald)', marginTop: '0.5rem', fontWeight: '700', fontSize: '1rem' }}>
                          Status: {activeTrip.etaMessage}
                        </div>
                      </div>

                      {activeTrip.status === 'COMPLETED' ? (
                        <div style={{ background: 'rgba(62,142,87,0.1)', padding: '1rem', borderRadius: '12px' }}>
                          <span style={{ fontSize: '0.85rem', fontWeight: '700' }}>Rate your ride:</span>
                          <div className="star-rating">
                            {[1, 2, 3, 4, 5].map(star => (
                              <Star 
                                key={star} 
                                className={`star-icon ${passengerRating >= star ? 'filled' : ''}`}
                                onClick={() => setPassengerRating(star)}
                              />
                            ))}
                          </div>
                          <input 
                            type="text" className="input-field" placeholder="Write feedback..." style={{ width: '100%', marginBottom: '0.5rem' }}
                            value={passengerReview} onChange={e => setPassengerReview(e.target.value)}
                          />
                          <button onClick={handleSubmitRating} className="btn" style={{ width: '100%' }}>
                            Submit Rating
                          </button>
                        </div>
                      ) : (
                        <div style={{ display: 'flex', gap: '0.5rem' }}>
                          <button onClick={() => handleTripAction('cancel')} className="btn btn-secondary" style={{ flex: 1 }}>
                            Cancel Trip
                          </button>
                          <button onClick={handleSOS} className="btn btn-danger" style={{ flex: 1 }}>
                            <ShieldAlert size={16} /> SOS Emergency
                          </button>
                        </div>
                      )}
                    </div>
                  )
                )}

                {activeTab === 'referrals' && (
                  <div className="glass-card">
                    <div className="card-title">
                      <Award size={18} />
                      <span>Referrals System</span>
                    </div>
                    <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginBottom: '1rem' }}>
                      Invite friends to earn credit! Invite passengers to get 1,000 RWF each, or invite drivers to earn 2,000 RWF.
                    </p>
                    
                    <div style={{ background: 'var(--bg-primary)', border: '1px dashed var(--accent-emerald)', padding: '1rem', borderRadius: '12px', textAlign: 'center', marginBottom: '1.5rem' }}>
                      <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Your Unique Code</div>
                      <div style={{ fontSize: '1.4rem', fontWeight: '800', color: 'var(--accent-emerald)', letterSpacing: '1px', marginTop: '0.2rem' }}>
                        {currentUser.referralCode}
                      </div>
                    </div>

                    <div className="list-item">
                      <span className="list-item-title">Total Earned Credits</span>
                      <span className="list-item-title" style={{ color: 'var(--accent-emerald)' }}>
                        {currentUser.rideCredits.toLocaleString()} RWF
                      </span>
                    </div>
                  </div>
                )}
              </>
            ) : (
              /* Driver Sidebar */
              <>
                {activeTab === 'dashboard' && (
                  <>
                    {/* Stats Banners Row (Driver Dashboard Option) */}
                    <div className="stats-row" style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '1.5rem', marginBottom: '1.25rem', width: '100%' }}>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Trips Completed</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>42 Trips</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>All-time history on Vora</span>
                      </div>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Weekly Earnings</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>84,000 RWF</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Past 7 days income</span>
                      </div>
                      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', padding: '1.5rem' }}>
                        <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', textTransform: 'uppercase', fontWeight: '700', letterSpacing: '0.5px' }}>Monthly Earnings</span>
                        <strong style={{ fontSize: '2rem', color: 'var(--accent-emerald)', fontFamily: 'Outfit', fontWeight: '800' }}>312,000 RWF</strong>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Past 30 days income</span>
                      </div>
                    </div>

                    {/* Recent Earnings Activity Panel */}
                    <div className="glass-card" style={{ width: '100%', marginBottom: '1.25rem' }}>
                      <div className="card-title">
                        <Clock size={18} />
                        <span>Recent Earnings Activity</span>
                      </div>
                      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                        <div className="list-item" style={{ padding: '0.75rem 0' }}>
                          <div>
                            <strong style={{ fontSize: '0.9rem' }}>Downtown Kigali &rarr; Kimironko</strong>
                            <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Today, 8:40 AM • Completed</div>
                          </div>
                           <span style={{ fontWeight: '700', color: 'var(--accent-emerald)' }}>+3,200 RWF</span>
                        </div>
                        <div className="list-item" style={{ padding: '0.75rem 0' }}>
                          <div>
                            <strong style={{ fontSize: '0.9rem' }}>Kigali Heights &rarr; Kimironko Market</strong>
                            <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Yesterday, 3:15 PM • Completed</div>
                          </div>
                          <span style={{ fontWeight: '700', color: 'var(--accent-emerald)' }}>+2,100 RWF</span>
                        </div>
                      </div>
                      
                      {/* CTA to Update Hours */}
                      <button 
                        className="btn" 
                        style={{ width: '100%', marginTop: '1.25rem', padding: '0.85rem' }}
                        onClick={() => { setActiveTab('schedule'); setErrorMsg(''); setSuccessMsg(''); }}
                      >
                        <Calendar size={16} /> Update Work Hours
                      </button>
                    </div>
                    {driverProfile ? (
                      <div className="glass-card">
                        <div className="card-title">
                          <User size={18} />
                          <span>Verification Profile</span>
                        </div>
                        
                        <div className="list-item">
                          <span>Status</span>
                          <span className={`badge ${
                            driverProfile.status === 'APPROVED' ? 'badge-approved' : 
                            driverProfile.status === 'REJECTED' ? 'badge-rejected' : 'badge-pending'
                          }`}>
                            {driverProfile.status}
                          </span>
                        </div>

                        {driverProfile.rejectionReason && (
                          <div className="badge badge-rejected" style={{ display: 'block', marginTop: '0.5rem', textWrap: 'wrap' }}>
                            Rejection Details: {driverProfile.rejectionReason}
                          </div>
                        )}

                        {driverProfile.status !== 'APPROVED' && (
                          <div style={{ marginTop: '1rem', padding: '1rem', background: 'var(--bg-primary)', borderRadius: '12px' }}>
                            <div style={{ fontSize: '0.85rem', fontWeight: '700', marginBottom: '0.5rem' }}>Simulated Prechecks Checklist</div>
                            <div className="list-item" style={{ padding: '0.35rem 0' }}>
                              <span style={{ fontSize: '0.8' }}>AI document reading</span>
                              <span>{driverProfile.aiChecked ? '✔ PASS' : '⏳ PENDING'}</span>
                            </div>
                            <div className="list-item" style={{ padding: '0.35rem 0' }}>
                              <span style={{ fontSize: '0.8' }}>Vehicle owner consent</span>
                              <span>{driverProfile.ownerApproved ? '✔ SIGNED' : '⏳ PENDING'}</span>
                            </div>
                            
                            {driverProfile.status === 'PENDING_OWNER' && (
                              <button onClick={simulateOwnerApproval} className="btn" style={{ width: '100%', marginTop: '0.75rem', padding: '0.5rem' }}>
                                Simulate Owner Approval API
                              </button>
                            )}
                          </div>
                        )}

                        {driverProfile.status === 'APPROVED' && (
                          <div style={{ marginTop: '1.25rem' }}>
                            <div style={{ display: 'flex', justifycontent: 'space-between', alignitems: 'center', marginbottom: '1.25rem' }}>
                              <span style={{ fontWeight: '700' }}>Active Status: <strong>{driverProfile.isOnline ? 'Online' : 'Offline'}</strong></span>
                            </div>
                            <div style={{ display: 'flex', gap: '0.5rem' }}>
                              <button onClick={() => toggleOnlineState(true)} className="btn" style={{ flex: 1 }}>
                                Go Online
                              </button>
                              <button onClick={() => toggleOnlineState(false)} className="btn btn-secondary" style={{ flex: 1 }}>
                                Go Offline
                              </button>
                            </div>
                          </div>
                        )}
                      </div>
                    ) : (
                      /* Document uploads */
                      <div className="glass-card">
                        <div className="card-title">
                          <UploadCloud size={18} />
                          <span>Become Vora Driver</span>
                        </div>
                        <form onSubmit={handleDocsSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                          <div className="form-group">
                            <label>National ID Image URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.nationalIdUrl} onChange={e => setDocsForm({...docsForm, nationalIdUrl: e.target.value})}
                            />
                          </div>
                          <div className="form-group">
                            <label>Driving License Image URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.licenseUrl} onChange={e => setDocsForm({...docsForm, licenseUrl: e.target.value})}
                            />
                          </div>
                          <div className="form-group">
                            <label>Insurance Certificate URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.insuranceUrl} onChange={e => setDocsForm({...docsForm, insuranceUrl: e.target.value})}
                            />
                          </div>
                          <div className="form-group">
                            <label>Vehicle Registration URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.registrationUrl} onChange={e => setDocsForm({...docsForm, registrationUrl: e.target.value})}
                            />
                          </div>
                          <div className="form-group">
                            <label>Selfie Photo URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.selfieUrl} onChange={e => setDocsForm({...docsForm, selfieUrl: e.target.value})}
                            />
                          </div>
                          <div className="form-group">
                            <label>Vehicle Photo URL</label>
                            <input 
                              type="text" className="input-field" required
                              value={docsForm.vehiclePhotosUrl} onChange={e => setDocsForm({...docsForm, vehiclePhotosUrl: e.target.value})}
                            />
                          </div>

                          <div className="form-group">
                            <label>Vehicle Owner</label>
                            <select 
                              className="input-field"
                              value={docsForm.ownerApprovalType} 
                              onChange={e => setDocsForm({...docsForm, ownerApprovalType: e.target.value})}
                            >
                              <option value="SIGNED_LETTER">📝 Signed Authorization Letter</option>
                              <option value="OWNER_APP_CONFIRMATION">📲 Request Owner Confirmation</option>
                            </select>
                          </div>

                          {docsForm.ownerApprovalType === 'SIGNED_LETTER' ? (
                            <div className="form-group">
                              <label>Signed Letter URL</label>
                              <input 
                                type="text" className="input-field" required
                                value={docsForm.signedAuthorizationUrl} onChange={e => setDocsForm({...docsForm, signedAuthorizationUrl: e.target.value})}
                              />
                            </div>
                          ) : (
                            <div className="form-group">
                              <label>Owner Phone Number</label>
                              <input 
                                type="tel" className="input-field" required
                                value={docsForm.ownerPhoneNumber} onChange={e => setDocsForm({...docsForm, ownerPhoneNumber: e.target.value})}
                              />
                            </div>
                          )}

                          <div style={{ display: 'flex', gap: '0.5rem', marginTop: '1rem' }}>
                            <button type="button" onClick={fillDemoDocs} className="btn btn-secondary" style={{ flex: 1 }}>
                              Fill Demo Details
                            </button>
                            <button type="submit" className="btn" style={{ flex: 1 }}>
                              Upload
                            </button>
                          </div>
                        </form>
                      </div>
                    )}

                    {driverProfile?.status === 'APPROVED' && (
                      <div className="glass-card">
                        <div className="card-title">
                          <Navigation size={18} />
                          <span>Driver Operational Desk</span>
                        </div>
                        {activeTrip ? (
                          <div>
                            <div className="list-item">
                              <span>Status:</span>
                              <strong style={{ color: 'var(--accent-emerald)' }}>{activeTrip.status}</strong>
                            </div>
                            <div className="list-item">
                              <span>Route:</span>
                              <span>{activeTrip.pickupAddress} $\rightarrow$ {activeTrip.destinationAddress}</span>
                            </div>
                            <div className="list-item" style={{ marginBottom: '1rem' }}>
                              <span>Fare:</span>
                              <strong style={{ color: 'var(--accent-emerald)' }}>{activeTrip.fare.toLocaleString()} RWF</strong>
                            </div>

                            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                              {activeTrip.status === 'REQUESTED' && (
                                <button onClick={() => handleTripAction('accept')} className="btn">
                                  Accept Booking Request
                                </button>
                              )}
                              {activeTrip.status === 'ACCEPTED' && (
                                <button onClick={() => handleTripAction('arrive')} className="btn">
                                  Declare Arrival at Pickup
                                </button>
                              )}
                              {activeTrip.status === 'ARRIVED' && (
                                <button onClick={() => handleTripAction('start')} className="btn">
                                  Start Trip (Passenger Onboard)
                                </button>
                              )}
                              {activeTrip.status === 'IN_PROGRESS' && (
                                <button onClick={() => handleTripAction('complete')} className="btn">
                                  Complete Trip & Collect Fare
                                </button>
                              )}
                              {activeTrip.status === 'COMPLETED' && (
                                <button onClick={() => setActiveTrip(null)} className="btn btn-secondary" style={{ width: '100%' }}>
                                  Back to Dashboard
                                </button>
                              )}
                            </div>
                          </div>
                        ) : (
                          <div style={{ textAlign: 'center', padding: '1rem', color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
                            No active matched bookings. Make sure your status is ONLINE.
                          </div>
                        )}
                      </div>
                    )}
                  </>
                )}

                {activeTab === 'schedule' && (
                  <div className="glass-card">
                    <div className="card-title">
                      <Calendar size={18} />
                      <span>Set Work Hours</span>
                    </div>
                    <form onSubmit={handleAddSchedule} style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                      <div className="form-group">
                        <label>Day of Week</label>
                        <select 
                          className="input-field"
                          value={newSchedule.dayOfWeek}
                          onChange={e => setNewSchedule({...newSchedule, dayOfWeek: e.target.value})}
                        >
                          <option value="MONDAY">Monday</option>
                          <option value="TUESDAY">Tuesday</option>
                          <option value="WEDNESDAY">Wednesday</option>
                          <option value="THURSDAY">Thursday</option>
                          <option value="FRIDAY">Friday</option>
                          <option value="SATURDAY">Saturday</option>
                          <option value="SUNDAY">Sunday</option>
                        </select>
                      </div>
                      
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.5rem' }}>
                        <div className="form-group">
                          <label>Start Time</label>
                          <input 
                            type="time" className="input-field" required
                            value={newSchedule.startTime} onChange={e => setNewSchedule({...newSchedule, startTime: e.target.value})}
                          />
                        </div>
                        <div className="form-group">
                          <label>End Time</label>
                          <input 
                            type="time" className="input-field" required
                            value={newSchedule.endTime} onChange={e => setNewSchedule({...newSchedule, endTime: e.target.value})}
                          />
                        </div>
                      </div>

                      <button type="submit" className="btn" style={{ marginTop: '0.5rem' }}>
                        <Plus size={16} /> Add Hours Block
                      </button>
                    </form>
                  </div>
                )}
              </>
            ))}

          </div>

          {/* Right Column: Wide Viewport (Map & Density Counts) */}
          <div className="main-view-panel">
            {/* Kigali Map Canvas Simulation */}
            <div className="glass-card" style={{ flex: 1, display: 'flex', flexDirection: 'column', minHeight: '420px' }}>
              <div className="card-title" style={{ marginBottom: '0.75rem' }}>
                <Navigation size={18} className="online-dot" />
                <span>Vora P2P Real-Time Live Tracking Map</span>
              </div>
              <div className="map-container" style={{ flex: 1 }}>
                <canvas ref={canvasRef} width="600" height="420" className="map-canvas" />
                <div className="map-overlay">
                  <Compass size={14} className="spinner" />
                  <span>Kigali Routes (Heights $\leftrightarrow$ Kimironko)</span>
                </div>
              </div>
            </div>

            {/* Verification pending admin review panel */}
            {activeTab === 'admin' && (
              <div className="glass-card">
                <div className="card-title">
                  <ShieldCheck size={18} />
                  <span>Human Admin Approvals Portal</span>
                </div>
                {driverProfile ? (
                  <div style={{ background: 'var(--bg-primary)', padding: '1.25rem', borderRadius: '12px' }}>
                    <div style={{ fontWeight: '700', fontSize: '1rem' }}>Driver Candidate: {currentUser.name}</div>
                    <div style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>Status: {driverProfile.status}</div>
                    <div className="list-item" style={{ padding: '0.5rem 0', fontSize: '0.85rem' }}>
                      <span>AI Pre-Screen: <strong>{driverProfile.aiChecked ? '✔ PASS' : '⏳ PENDING'}</strong></span>
                    </div>
                    <div className="list-item" style={{ padding: '0.5rem 0', fontSize: '0.85rem' }}>
                      <span>Owner Approval: <strong>{driverProfile.ownerApproved ? '✔ SIGNED' : '⏳ PENDING'}</strong></span>
                    </div>
                    <div style={{ display: 'flex', gap: '0.5rem', marginTop: '1.25rem' }}>
                      <button onClick={() => handleAdminApproval(driverProfile.id, false)} className="btn btn-secondary btn-danger" style={{ flex: 1 }}>
                        Reject Details
                      </button>
                      <button onClick={() => handleAdminApproval(driverProfile.id, true)} className="btn" style={{ flex: 1 }}>
                        Approve Profile
                      </button>
                    </div>
                  </div>
                ) : (
                  <div style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', textAlign: 'center' }}>
                    No pending driver verification profiles to review. Register or upgrade a driver account first.
                  </div>
                )}
              </div>
            )}

            {/* List active schedule details */}
            {roleMode === 'DRIVER' && activeTab === 'schedule' && (
              <div className="glass-card">
                <div className="card-title">
                  <CheckCircle2 size={18} />
                  <span>Your Configured Schedules</span>
                </div>
                {driverSchedules.length === 0 ? (
                  <div style={{ textAlign: 'center', padding: '1rem', fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
                    No active schedules set. Use the left panel to configure hours!
                  </div>
                ) : (
                  driverSchedules.map((sched, idx) => (
                    <div key={idx} className="list-item">
                      <div>
                        <strong>{sched.dayOfWeek}</strong>
                        <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                          {sched.startTime} - {sched.endTime}
                        </div>
                      </div>
                      <button 
                        onClick={() => handleDeleteSchedule(sched.id)} 
                        style={{ background: 'transparent', border: 'none', color: 'var(--danger)', cursor: 'pointer' }}
                      >
                        <Trash2 size={16} />
                      </button>
                    </div>
                  ))
                )}
              </div>
            )}

            {/* Kigali Density Zones Widget */}
            <div className="glass-card">
              <div className="card-title">
                <Compass size={18} />
                <span>Kigali Available Vehicles Density</span>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '1rem' }}>
                {zones.map((zone, idx) => (
                  <div key={idx} style={{ background: 'var(--bg-primary)', border: '1px solid var(--border-light)', borderRadius: '12px', padding: '1.25rem' }}>
                    <div style={{ fontWeight: '800', fontSize: '1rem', color: 'var(--text-primary)' }}>{zone.zoneName}</div>
                    <div style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', marginTop: '0.5rem' }}>
                      Online vehicles: 🚗 {zone.onlineCarsCount} | 🏍️ {zone.onlineMotosCount}
                    </div>
                  </div>
                ))}
              </div>
            </div>

          </div>
        </div>
      </div>
      )}
    </div>
  );
}

export default App;
