import React, { useState, useEffect } from 'react';
import {
  Thermometer,
  Droplets,
  Wind,
  Activity,
  LayoutDashboard,
  History,
  Settings,
  Bell,
  Cpu,
  Wifi,
  ChevronRight
} from 'lucide-react';
import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer
} from 'recharts';
import { motion, AnimatePresence } from 'framer-motion';

// Mock data for the chart
const data = [
  { time: '12:00', temp: 22.5 },
  { time: '13:00', temp: 23.1 },
  { time: '14:00', temp: 23.8 },
  { time: '15:00', temp: 24.5 },
  { time: '16:00', temp: 24.2 },
  { time: '17:00', temp: 23.5 },
  { time: '18:00', temp: 23.0 },
  { time: '19:00', temp: 22.8 },
  { time: '20:00', temp: 22.4 },
];

const App = () => {
  const [temperature, setTemperature] = useState(23.5);
  const [showSettings, setShowSettings] = useState(false);
  const [gatewayIp, setGatewayIp] = useState('192.168.4.1'); // Default ESP32 SoftAP IP
  const [connectionType, setConnectionType] = useState('simulated'); // 'simulated', 'offline_wifi', 'serial'

  // Simulate or Fetch Data
  useEffect(() => {
    const updateData = async () => {
      if (connectionType === 'simulated') {
        setTemperature(prev => +(prev + (Math.random() - 0.5) * 0.2).toFixed(1));
      } else if (connectionType === 'offline_wifi') {
        try {
          const res = await fetch(`http://${gatewayIp}/data`);
          const data = await res.json();
          setTemperature(data.temp);
        } catch (e) {
          console.error("WiFi Fetch Failed", e);
        }
      }
    };

    const interval = setInterval(updateData, 3000);
    return () => clearInterval(interval);
  }, [connectionType, gatewayIp]);

  return (
    <div className="main-container">
      {/* Sidebar - Desktop Only */}
      <aside className="sidebar glass-card p-6 flex flex-col gap-8">
        <div className="flex items-center gap-3 mb-4">
          <div className="w-10 h-10 bg-cyan-500 rounded-xl flex items-center justify-center glow-bg-cyan">
            <Thermometer className="text-[#0a0c10]" size={24} />
          </div>
          <h1 className="text-2xl font-bold heading-font text-white">T-Sense</h1>
        </div>

        <nav className="flex flex-col gap-2">
          <NavItem icon={<LayoutDashboard size={20} />} label="Dashboard" active />
          <NavItem icon={<History size={20} />} label="Analytics" />
          <NavItem icon={<Cpu size={20} />} label="Devices" />
          <NavItem icon={<Bell size={20} />} label="Alerts" />
          <NavItem icon={<Settings size={20} />} label="Settings" />
        </nav>

        <div className="mt-auto">
          <div className="glass-card p-4 bg-white/5 border-white/10">
            <div className="flex items-center gap-2 text-sm text-green-400 mb-2">
              <span className="w-2 h-2 bg-green-400 rounded-full pulse"></span>
              ESP32 Connected
            </div>
            <p className="text-xs text-white/40">IP: 192.168.1.45</p>
          </div>
        </div>
      </aside>

      {/* Main Content */}
      <main className="flex-1 overflow-y-auto pr-2 flex flex-col gap-6">
        {/* Header */}
        <header className="flex justify-between items-center py-2 px-4">
          <div className="flex flex-col">
            <h2 className="text-4xl font-extrabold heading-font heading-gradient tracking-tight">T-SENSE GATEWAY</h2>
            <div className="flex items-center gap-2 mt-1">
              <span className="text-white/50 text-xs font-medium uppercase tracking-widest">Live Monitoring</span>
              <span className="w-1 h-1 bg-white/20 rounded-full"></span>
              <span className="text-cyan-400 text-xs font-medium">Room B Sensor</span>
            </div>
          </div>
          <div className="flex gap-4 items-center">
            <div className="hidden md:flex flex-col items-end mr-2">
              <span className="text-[10px] text-white/30 uppercase font-bold">System Status</span>
              <span className="text-xs text-green-400 font-medium">HEALTHY</span>
            </div>
            <div className="w-12 h-12 bg-white/5 rounded-2xl flex items-center justify-center border border-white/10 relative cursor-pointer hover:bg-white/10 transition-colors" onClick={() => setShowSettings(!showSettings)}>
              <Settings size={20} className="text-white/60" />
              {connectionType !== 'simulated' && (
                <span className="absolute top-3 right-3 w-2 h-2 bg-green-500 rounded-full border-2 border-[#12161c]"></span>
              )}
            </div>
          </div>
        </header>

        {/* Top Grid: Main Gauge and Stats */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <div className="lg:col-span-2 glass-card p-8 flex flex-col items-center justify-center relative overflow-hidden h-[400px]">
            {/* Simple Background Glow */}
            <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-64 h-64 bg-cyan-500/10 blur-[100px] rounded-full"></div>

            {/* Gauge */}
            <div className="relative z-10 flex flex-col items-center">
              <div className="text-[84px] font-bold heading-font tabular-nums leading-none">
                {temperature}<span className="text-4xl align-top">°C</span>
              </div>
              <div className="mt-4 px-4 py-1 bg-green-500/20 border border-green-500/40 rounded-full text-green-400 text-sm font-medium flex items-center gap-2">
                <Activity size={14} />
                STABLE
              </div>

              {/* Visual Gauge Arc (Simplified with SVG) */}
              <svg className="absolute -top-10 -bottom-10 w-[300px] h-[300px] -rotate-90">
                <circle
                  cx="150"
                  cy="150"
                  r="130"
                  fill="none"
                  stroke="rgba(255,255,255,0.05)"
                  strokeWidth="12"
                  strokeDasharray="816"
                  strokeDashoffset="200"
                  strokeLinecap="round"
                />
                <motion.circle
                  cx="150"
                  cy="150"
                  r="130"
                  fill="none"
                  stroke="url(#gaugeGradient)"
                  strokeWidth="12"
                  strokeDasharray="816"
                  initial={{ strokeDashoffset: 816 }}
                  animate={{ strokeDashoffset: 816 - (temperature * 8.16) }}
                  transition={{ duration: 1.5, ease: "easeOut" }}
                  strokeLinecap="round"
                />
                <defs>
                  <linearGradient id="gaugeGradient" x1="0%" y1="0%" x2="100%" y2="0%">
                    <stop offset="0%" stopColor="#00f2ff" />
                    <stop offset="100%" stopColor="#ff8c00" />
                  </linearGradient>
                </defs>
              </svg>
            </div>

            <div className="mt-auto w-full flex justify-between text-white/40 text-xs px-10">
              <span>0°C</span>
              <span>OPTIMAL (22-24°C)</span>
              <span>100°C</span>
            </div>
          </div>

          <div className="flex flex-col gap-6 justify-center">
            <StatCard
              icon={<Thermometer className="text-orange-400" />}
              label="Status"
              value="Optimal"
              desc="Temperature is within 22-24°C"
            />
            <StatCard
              icon={<Cpu className="text-cyan-400" />}
              label="Gateway Node"
              value="ACTIVE"
              desc="Room B Proxy"
            />
            <StatCard
              icon={<Wifi className="text-green-400" />}
              label="Link Type"
              value={connectionType === 'serial' ? 'USB Serial' : connectionType === 'offline_wifi' ? 'Local AP' : 'Debug'}
              desc="No Internet Required"
            />
          </div>
        </div>

        {/* Bottom Grid: Chart and Alerts */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 mb-10">
          <div className="lg:col-span-2 glass-card p-8 min-h-[400px] flex flex-col relative">
            <div className="flex justify-between items-center mb-6 relative z-20">
              <div>
                <h3 className="font-bold text-xl heading-font text-white">Temperature History</h3>
                <p className="text-xs text-white/40">Real-time fluctuations across DS18B20</p>
              </div>
              <select className="bg-white/5 border border-white/10 rounded-xl text-xs px-3 py-2 text-white/80 outline-none focus:border-cyan-500/50 transition-colors">
                <option>Last 24 Hours</option>
                <option>Last 7 Days</option>
              </select>
            </div>

            <div className="relative flex-1 w-full mt-4" style={{ height: '240px' }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={data} margin={{ top: 0, right: 0, left: 0, bottom: 0 }}>
                  <defs>
                    <linearGradient id="colorTemp" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#00f2ff" stopOpacity={0.4} />
                      <stop offset="95%" stopColor="#00f2ff" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.03)" vertical={false} />
                  <XAxis
                    dataKey="time"
                    hide={true}
                  />
                  <YAxis
                    hide={true}
                    domain={['auto', 'auto']}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: 'rgba(18, 22, 28, 0.9)',
                      border: '1px solid rgba(255,255,255,0.1)',
                      borderRadius: '16px',
                      backdropFilter: 'blur(10px)',
                      boxShadow: '0 10px 30px rgba(0,0,0,0.5)'
                    }}
                    itemStyle={{ color: '#fff' }}
                    cursor={{ stroke: 'rgba(0, 242, 255, 0.2)', strokeWidth: 2 }}
                  />
                  <Area
                    type="monotone"
                    dataKey="temp"
                    stroke="#00f2ff"
                    strokeWidth={4}
                    fillOpacity={1}
                    fill="url(#colorTemp)"
                    animationDuration={1500}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          </div>

          <div className="glass-card p-6 flex flex-col gap-4">
            <h3 className="font-semibold text-lg flex justify-between">
              Active Alerts
              <span className="bg-red-500/20 text-red-500 text-[10px] px-2 py-0.5 rounded-full">1 ACTIVE</span>
            </h3>

            <div className="flex flex-col gap-3 overflow-y-auto">
              <AlertItem
                title="High Temp Warning"
                time="2 mins ago"
                type="error"
                desc="Threshold > 25°C exceeded (25.4°C)"
              />
              <AlertItem
                title="Sensor Reconnected"
                time="15 mins ago"
                type="success"
                desc="Signal recovered successfully."
              />
            </div>

            <button className="mt-auto w-full py-3 bg-white/5 hover:bg-white/10 border border-white/10 rounded-xl text-sm transition-colors flex items-center justify-center gap-2">
              View All Logs
              <ChevronRight size={16} />
            </button>
          </div>
        </div>
      </main>

      {/* Connection Settings Modal */}
      <AnimatePresence>
        {showSettings && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 z-50 flex items-center justify-center p-6 bg-black/60 backdrop-blur-md"
            onClick={() => setShowSettings(false)}
          >
            <motion.div
              initial={{ scale: 0.9, y: 20 }}
              animate={{ scale: 1, y: 0 }}
              exit={{ scale: 0.9, y: 20 }}
              className="glass-card w-full max-w-md p-8 flex flex-col gap-6"
              onClick={e => e.stopPropagation()}
            >
              <div>
                <h3 className="text-2xl font-bold heading-font mb-2">Gateway Settings</h3>
                <p className="text-white/40 text-sm">Configure how T-Sense receives data.</p>
              </div>

              <div className="flex flex-col gap-4">
                <div className="flex bg-white/5 p-1 rounded-xl">
                  {['simulated', 'offline_wifi', 'serial'].map(type => (
                    <button
                      key={type}
                      onClick={() => setConnectionType(type)}
                      className={`flex-1 py-2 text-xs font-semibold rounded-lg capitalize transition-all ${connectionType === type ? 'bg-cyan-500 text-[#0a0c10]' : 'text-white/40 hover:text-white'
                        }`}
                    >
                      {type === 'offline_wifi' ? 'ESP32 Wi-Fi' : type}
                    </button>
                  ))}
                </div>

                {connectionType === 'offline_wifi' && (
                  <div className="flex flex-col gap-2">
                    <p className="text-xs text-white/50 mb-2">Connect your phone/PC directly to the ESP32's Wi-Fi network (No internet needed).</p>
                    <label className="text-xs text-white/40 uppercase font-bold">ESP32 Gateway IP</label>
                    <input
                      type="text"
                      value={gatewayIp}
                      onChange={e => setGatewayIp(e.target.value)}
                      className="bg-white/5 border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-cyan-500/50 text-white"
                      placeholder="e.g. 192.168.4.1"
                    />
                  </div>
                )}

                {connectionType === 'serial' && (
                  <div className="p-4 bg-orange-500/10 border border-orange-500/20 rounded-xl">
                    <p className="text-orange-400 text-xs">
                      Serial connection requires the Tauri Serial Plugin. Data will be read via USB at 115200 baud.
                    </p>
                  </div>
                )}
              </div>

              <button
                onClick={() => setShowSettings(false)}
                className="w-full py-4 bg-white text-[#0a0c10] font-bold rounded-2xl hover:bg-cyan-400 transition-colors mt-2"
              >
                Save Configuration
              </button>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
};

const NavItem = ({ icon, label, active = false }) => (
  <div className={`flex items-center gap-4 px-4 py-3 rounded-xl cursor-pointer transition-all ${active ? 'bg-cyan-500/10 text-cyan-400 border border-cyan-500/20 shadow-lg glow-cyan' : 'text-white/40 hover:text-white hover:bg-white/5'
    }`}>
    {icon}
    <span className="font-medium">{label}</span>
  </div>
);

const StatCard = ({ icon, label, value, desc }) => (
  <div className="glass-card p-5 flex flex-col gap-1 hover:scale-[1.02] transition-transform cursor-default">
    <div className="flex justify-between items-center mb-1">
      <span className="text-white/40 text-xs uppercase tracking-wider font-semibold">{label}</span>
      <div className="w-8 h-8 rounded-lg bg-white/5 flex items-center justify-center">
        {icon}
      </div>
    </div>
    <div className="text-2xl font-bold heading-font">{value}</div>
    <div className="text-white/30 text-[10px]">{desc}</div>
  </div>
);

const AlertItem = ({ title, time, desc, type }) => (
  <div className="p-3 bg-white/5 border border-white/5 rounded-xl flex flex-col gap-1">
    <div className="flex justify-between items-center">
      <span className={`text-xs font-semibold ${type === 'error' ? 'text-red-400' : 'text-green-400'}`}>{title}</span>
      <span className="text-[10px] text-white/20">{time}</span>
    </div>
    <p className="text-[11px] text-white/40 line-clamp-1">{desc}</p>
  </div>
);

export default App;
