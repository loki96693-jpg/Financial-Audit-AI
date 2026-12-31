package com.financialaudit.ai;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.view.Gravity;
import android.widget.*;
import java.text.NumberFormat;
import java.util.Locale;

public class MainActivity extends Activity {
  private EditText assets, liabilities, equity;
  private TextView result;
  private final NumberFormat money = NumberFormat.getNumberInstance(new Locale("th", "TH"));
  @Override public void onCreate(Bundle state) {
    super.onCreate(state);
    LinearLayout root = new LinearLayout(this); root.setOrientation(1); root.setPadding(32,40,32,24); root.setBackgroundColor(Color.rgb(247,249,252));
    TextView title = new TextView(this); title.setText("FINANCIAL AUDIT AI"); title.setTextSize(24); title.setTextColor(Color.rgb(20,42,75)); title.setGravity(Gravity.CENTER); title.setTypeface(null,1); root.addView(title);
    TextView sub = new TextView(this); sub.setText("เครื่องมือตรวจสอบสมการบัญชี • เวอร์ชันทดลอง"); sub.setTextSize(14); sub.setGravity(Gravity.CENTER); sub.setPadding(0,8,0,28); root.addView(sub);
    assets=field(root,"สินทรัพย์รวม (บาท)"); liabilities=field(root,"หนี้สินรวม (บาท)"); equity=field(root,"ส่วนของผู้ถือหุ้น (บาท)");
    Button check=new Button(this); check.setText("ตรวจสอบสมการบัญชี"); root.addView(check); check.setOnClickListener(v->audit());
    result=new TextView(this); result.setText("กรอกตัวเลขเพื่อเริ่มตรวจสอบ"); result.setTextSize(16); result.setTextColor(Color.DKGRAY); result.setPadding(0,24,0,0); root.addView(result);
    TextView note=new TextView(this); note.setText("หมายเหตุ: รุ่นนี้เป็น MVP สำหรับทดสอบสมการ สินทรัพย์ = หนี้สิน + ส่วนของผู้ถือหุ้น ยังไม่ใช่ระบบ AI ตรวจสอบงบการเงินเต็มรูปแบบ"); note.setTextSize(12); note.setTextColor(Color.GRAY); note.setPadding(0,32,0,0); root.addView(note);
    setContentView(root);
  }
  private EditText field(LinearLayout root,String label){ TextView t=new TextView(this); t.setText(label); t.setTextSize(14); t.setTextColor(Color.DKGRAY); root.addView(t); EditText e=new EditText(this); e.setSingleLine(true); e.setInputType(8194); e.setHint("0.00"); root.addView(e); return e; }
  private void audit(){ try { double a=Double.parseDouble(assets.getText().toString().replace(",","")); double l=Double.parseDouble(liabilities.getText().toString().replace(",","")); double eq=Double.parseDouble(equity.getText().toString().replace(",","")); double diff=a-(l+eq); if(Math.abs(diff)<0.01){result.setText("✓ สมการบัญชีสมดุล\nสินทรัพย์: "+money.format(a)+" บาท\nหนี้สิน + ส่วนของผู้ถือหุ้น: "+money.format(l+eq)+" บาท"); result.setTextColor(Color.rgb(20,130,75));} else {result.setText("⚠ พบผลต่าง "+money.format(diff)+" บาท\nสินทรัพย์: "+money.format(a)+" บาท\nหนี้สิน + ส่วนของผู้ถือหุ้น: "+money.format(l+eq)+" บาท"); result.setTextColor(Color.rgb(190,70,30));} } catch(Exception ex){result.setText("กรุณากรอกตัวเลขให้ครบและถูกต้อง"); result.setTextColor(Color.RED);} }
}
