import React from 'react';
import ReactDOM from 'react-dom/client';
import { Activity, AlertTriangle, ArrowUpRight, FileCheck2, FileText, LayoutDashboard, Settings, ShieldCheck } from 'lucide-react';
import './style.css';

export function App() {
  const apiBase = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000';
  const [apiStatus, setApiStatus] = React.useState('กำลังตรวจสอบ');
  React.useEffect(() => {
    fetch(apiBase + '/health').then(r => r.ok ? r.json() : Promise.reject()).then(() => setApiStatus('เชื่อมต่อได้')).catch(() => setApiStatus('ยังไม่เชื่อมต่อ'));
  }, [apiBase]);
  return <div className="shell">
    <aside className="sidebar"><div className="brand"><ShieldCheck size={25}/><span>Financial Audit AI</span></div><div className="version">VERSION 2.0</div><nav><a className="active"><LayoutDashboard size={18}/> ภาพรวม</a><a><FileCheck2 size={18}/> ตรวจสอบงบการเงิน</a><a><FileText size={18}/> เอกสาร</a><a><Activity size={18}/> รายงาน</a><a><Settings size={18}/> ตั้งค่า</a></nav><div className="side-note">ระบบตรวจสอบบัญชี<br/>แบบมีหลักฐานอ้างอิง</div></aside>
    <main><header><div><small>WORKSPACE / OVERVIEW</small><h1>ศูนย์ควบคุมการตรวจสอบ</h1><p>ภาพรวมงานตรวจสอบและสถานะระบบ</p></div><div className="api-pill"><span className={apiStatus === 'เชื่อมต่อได้' ? 'dot ok' : 'dot'}></span> API: {apiStatus}</div></header>
      <section className="stats"><Metric icon={<FileText/>} label="ชุดงานตรวจสอบ" value="0" hint="ยังไม่มีงานตรวจสอบ"/><Metric icon={<AlertTriangle/>} label="ข้อยกเว้น" value="0" hint="รอข้อมูลจากการตรวจสอบ"/><Metric icon={<FileCheck2/>} label="เอกสารที่รับแล้ว" value="0" hint="PDF · Excel · CSV · Images"/><Metric icon={<ShieldCheck/>} label="สถานะระบบ" value="เริ่มต้น" hint="Audit engine รุ่นแรก" /></section>
      <section className="panel"><div className="panel-head"><div><h2>เริ่มงานตรวจสอบใหม่</h2><p>นำเข้าข้อมูลทางการเงินเพื่อเริ่มการตรวจสอบตามกฎ</p></div><button onClick={() => alert('โมดูลนำเข้าเอกสารจะเปิดใช้งานในขั้นตอนถัดไป')}>สร้างงานตรวจสอบ <ArrowUpRight size={16}/></button></div><div className="dropzone"><FileText size={34}/><strong>นำเข้าเอกสารทางการเงิน</strong><span>รองรับ PDF, XLSX, CSV, JPG และ PNG — โมดูล PDF/Excel/OCR อยู่ระหว่างพัฒนา</span></div></section>
      <section className="panel"><h2>ขอบเขตการตรวจสอบ</h2><div className="checks"><span>✓ งบแสดงฐานะการเงิน</span><span>✓ งบกำไรขาดทุน</span><span>✓ งบกระแสเงินสด</span><span>✓ งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ</span><span>✓ หมายเหตุประกอบงบการเงิน</span><span>✓ สมุดรายวันและบัญชีแยกประเภท</span></div></section>
      <footer>Financial Audit AI 2.0 · Prototype foundation · ผลการตรวจสอบต้องให้ผู้สอบบัญชี/ผู้มีหน้าที่ตรวจสอบทวนสอบ</footer>
    </main>
  </div>;
}
function Metric({icon,label,value,hint}:{icon:React.ReactNode,label:string,value:string,hint:string}) { return <article className="metric"><div className="metric-icon">{icon}</div><span>{label}</span><b>{value}</b><small>{hint}</small></article>; }
const rootElement = document.getElementById('root');\nif (rootElement) ReactDOM.createRoot(rootElement).render(<React.StrictMode><App/></React.StrictMode>);
