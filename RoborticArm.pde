import processing.net.*;
import peasy.*;
import oscP5.*;
import netP5.*;
import controlP5.*;
import java.util.*;
import java.io.File;
import java.util.Date;
import java.text.ParseException;
import java.util.Map.Entry;
import java.io.*;
import java.util.*;
import java.net.*;

File f = null;
PeasyCam cam;
Client hiwinClient;
OscP5 oscP5;

ControlP5 cp5;
Textarea consoleTextarea;
Textfield debugTextfield, secondDua, sf, a1f, a2f, a3f, a4f, a5f, a6f, ipTextfield, portTextfield;
Println console;
controlP5.Button SendB, playB, stopB, b1plus, b1minus, b2plus, b2minus, b3plus, b3minus, b4plus, b4minus, b5plus, b5minus, b6plus, b6minus, rTB, bHB, cSetControlQ, cSetDeleteQ, cSetModifyQ, cSave, cLoad, cPreview, cNew;
controlP5.Slider sli1, sli2, sli3, sli4, sli5, sli6, FilmSlide, speedSlider;
controlP5.ScrollableList Scro1;
controlP5.Icon HiwinConnectionCheck, ServoCheck, OSCCheck;
controlP5.ButtonBar r1;
controlP5.ListBox cueList;
ControlGroup messageBox;
controlP5.Textlabel cuel;

String hiwinAddress = "192.168.1.77";//馬達IP
int hiwinPort = 6666;//馬達Port

PShape s1, s2, s3, s4, s5, s6, s7;
color armColor = color(100, 100, 100);
boolean realtime =false, backHome = false, OSCSig =false, debugMode = false, scripIsplaying = false, hiwinIsonline = false, loadFileS = false, JsonPreview = false, listBoxisSelect = false, insertCheck =false, servoONOFF =false, disConnect, OSCIOisON = false;
int modeSelect =0;
int OSCsafeCheck = 0;
int armJsonDataNum, armJsonDataValue, LarmJsonDataNum, LarmJsonDataValue, JsonshowRuntime;
int modeSafty =0 ;
int script =0;
int playTime =0;
int countTime =0;
int to1data =0;
int playModeSelect = 0;
int orderCount =1;
int CueCOUNT = 1;
int mouseSelectItem =-1;
int messageBoxResult = -1;
int CCueNum, CCueValueNum;
int  saveFileS = 0;
int JsonPlayStep = 0;
int JsonPlayTime, JsonPlayStart, JsonCountTime, JsonCueisPlaying = 0;
int JsonorderCount = 0;
int dissconnectDataIn;
int serverIsConnect = 0;
int playSpeedpercent =100;
float JsonCueTimeSubtraction =0;
float  armRunTimeSubtraction;
float [] jsonJoint = {0, 0, 0, 0, 0, 0};
float[] ArmAngle = {0, 0, 0, 0, 0, 0};
float[] jsonInitAngle = {0, 0, 0, 0, 0, 0};
float[] jsonPArmAngle = {0, 0, 0, 0, 0, 0};
float[]  jsonArmAngle= {0, 0, 0, 0, 0, 0};
float[]  ArmAngleSubtraction= {0, 0, 0, 0, 0, 0};
float[]  cueArmAngle= {0, 0, 0, 0, 0, 0};
float[]  CueAngle = {0, 0, 0, 0, 0, 0};
float[]  CueAngleP = {0, 0, 0, 0, 0, 0};
float[] CueArmAngleSubtraction ={0, 0, 0, 0, 0, 0};
float[] OSCIOthread ={0, 0, 0, 0, 0, 0};
float[] OSCIO ={0, 0, 0, 0, 0, 0};
String[] paths, FileP;
String runTime = "";
String [] mouseMessage;
int[] axisLoc = {1100, 35};
String [] Mode = {"Jog", "OSC", "Script", "Debug", "Cue"};
String debugValue = "";
String jsonFile;
String feedBackM;
String messageBoxString = "";
String mCue, mSA1, mSA2, mSA3, mSA4, mSA5, mSA6, cueTime, cueTimeNext;
String jCue, jSA1, jSA2, jSA3, jSA4, jSA5, jSA6, jcueTime, jcueTimeP, jCueP, jSA1P, jSA2P, jSA3P, jSA4P, jSA5P, jSA6P;
String CueNum, CueValueNum, CueInfo;
String loadJsonFilePath;
Map<String, Object> hm = new HashMap<String, Object>();

JSONArray values;
JSONObject json;
JSONArray Armjson;
JSONObject LOADSAVEjson;
JSONArray group1;
JSONArray group2;
JSONArray LArmjson;
JSONArray Lvalues;
//axis1 : -170 to 170
//axis2 : -150 to 95
//axis3 : -85 to 185
//asix4 : -190 to 190
//asix5 : -135 to 135
//asix6 : -360 to 360

void setup() {
  size(1600, 1000, P3D);
  //surface.setResizable(true);
  //fullScreen(P3D);
  frameRate(60);
  cam = new PeasyCam(this, 0, 0, 0, 4500);
  cam.setYawRotationMode();
  cam.setMinimumDistance(1000);
  cam.setMaximumDistance(5000);
  hiwinClient = new Client(this, "127.0.0.1", hiwinPort);
  OscProperties properties = new OscProperties();
  properties.setRemoteAddress("127.0.0.1", 12000);
  properties.setListeningPort(9527);                     //接收OSC
  properties.setDatagramSize(1024);
  properties.setSRSP(OscProperties.ON);
  oscP5 = new OscP5(this, properties);
  ControlFont cf1 = new ControlFont(createFont("Arial", 12));
  ControlFont cf2 = new ControlFont(createFont("Arial", 12));
  s1 = loadShape("1476-1-F.obj");
  s2 = loadShape("1476-2-F.obj");
  s3 = loadShape("1476-3-F.obj");
  s4 = loadShape("1476-4-F.obj");
  s5 = loadShape("1476-5-F.obj");
  s6 = loadShape("1476-6-F.obj");
  s7 = loadShape("1476-7-F.obj");
  //exec("/usr/bin/say","robort");
  try {
    // cue new file
    f = new File(sketchPath("")+"data/json/");
    paths = f.list();
  }
  catch(Exception e) {
    // if any error occurs
    e.printStackTrace();
  }
  FileP = new String[paths.length];
  for (int x = 0; x< paths.length; x++) {
    FileP[x] = paths[x];
  }
  cp5 = new ControlP5(this);
  cp5.enableShortcuts();
  cp5.setAutoDraw(false);
  //------------------------------------------------------------------------------------------------Json選單------------------------------------------------------------------------------------------------
  Scro1 = cp5.addScrollableList("Json_Selector")
    .setLabel("SCRIPT MENU ( JSON FILE )")
    .setPosition(10, 25)
    .setOpen(false)
    .setSize(460, 750)
    .setBarHeight(30)
    .setItemHeight(30)
    .setFont(createFont("Arial", 10))
    .addItems(FileP);
  Scro1.getCaptionLabel().toUpperCase(false);
  cp5.getController("Json_Selector").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------檔案選單------------------------------------------------------------------------------------------------
  FilmSlide = cp5.addSlider("Fslider")
    .setLabel("Cue Number")
    .setPosition(230, height-60)
    .setSize(width-230, 30)
    .setRange(0, 100)
    .setValue(0)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("Fslider").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);
  //------------------------------------------------------------------------------------------------播放速度------------------------------------------------------------------------------------------------
  speedSlider = cp5.addSlider("playSpeed")
    .setLabel("Play Speeds (%)")
    .setPosition(125, height-60)
    .setSize(100, 30)
    .setRange(0, 100)
    .setValue(100)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("playSpeed").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);
  //----------------------------------------------------------------------------------------------Jog模式 A1------------------------------------------------------------------------------------------------
  sli1 =cp5.addSlider("axis_1")
    .setPosition(width-400+20, axisLoc[1])
    .setSize(310, 20)
    .setRange(-170, 170)
    .setValue(0)
    ;
  cp5.getController("axis_1").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------Jog模式 A2---------------------------------------------------------------------------------------------
  sli2 =cp5.addSlider("axis_2")
    .setPosition(width-400+20, axisLoc[1]+40)
    .setSize(310, 20)
    .setRange(-150, 95)
    .setValue(0)
    ;
  cp5.getController("axis_2").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------Jog模式 A3 --------------------------------------------------------------------------------------------
  sli3 =cp5.addSlider("axis_3")
    .setPosition(width-400+20, axisLoc[1]+80)
    .setSize(310, 20)
    .setRange(-85, 185)
    .setValue(0)
    ;
  cp5.getController("axis_3").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------Jog模式 A4------------------------------------------------------------------------------------------------
  sli4 =cp5.addSlider("axis_4")
    .setPosition(width-400+20, axisLoc[1]+120)
    .setSize(310, 20)
    .setRange(-190, 190)
    .setValue(0)
    ;
  cp5.getController("axis_4").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------Jog模式 A5------------------------------------------------------------------------------------------------
  sli5 =cp5.addSlider("axis_5")
    .setPosition(width-400+20, axisLoc[1]+160)
    .setSize(310, 20)
    .setRange(-135, 135)
    .setValue(0)
    ;
  cp5.getController("axis_5").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  //------------------------------------------------------------------------------------------------Jog模式 A6------------------------------------------------------------------------------------------------
  sli6 =cp5.addSlider("axis_6")
    .setPosition(width-400+20, axisLoc[1]+200)
    .setSize(310, 20)
    .setRange(-360, 360)
    .setValue(0)
    ;
  cp5.getController("axis_6").getCaptionLabel().align(ControlP5.LEFT, ControlP5.TOP_OUTSIDE).setPaddingX(0);
  //------------------------------------------------------------------------------------------------Console------------------------------------------------------------------------------------------------
  consoleTextarea = cp5.addTextarea("console")
    .setPosition(width-400-10, axisLoc[1]+270)
    .setSize(380, 500)
    .setFont(createFont("Arial", 12))
    .setLineHeight(14)
    .setColor(color(200))
    .setColorBackground(color(0, 80))
    .setColorForeground(color(255, 100));
  console = cp5.addConsole(consoleTextarea);
  //------------------------------------------------------------------------------------------------debug模式輸入------------------------------------------------------------------------------------------------
  debugTextfield = cp5.addTextfield("DebugInput")
    .setLabel("Debug Input")
    .setPosition(width/2-250, 40)
    .setSize(500, 40)
    .setFocus(true)
    .setColorBackground(color(208, 16, 76))
    .setAutoClear(true)
    .setFont(createFont("Arial", 8))
    .keepFocus(false);
  cp5.getController("DebugInput").getCaptionLabel().align(ControlP5.CENTER, ControlP5.TOP_OUTSIDE).setPaddingX(0);

  SendB=cp5.addButton("Send", 0, width/2+260, 40, 80, 40).setColorBackground(color(208, 16, 76)).setFont(createFont("Arial", 6));
  playB=cp5.addButton("Play", 0, 0, height-80, 60, 50).setColorBackground(color(134, 193, 102)).setFont(createFont("Arial", 6));
  stopB=cp5.addButton("Stop", 0, 60, height-80, 60, 50).setColorBackground(color(208, 16, 76)).setFont(createFont("Arial", 6));

  b1plus=cp5.addButton("a1P", 0, width-400+330, axisLoc[1], 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b1minus=cp5.addButton("a1M", 0, width-400, axisLoc[1], 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");
  b2plus=cp5.addButton("a2P", 0, width-400+330, axisLoc[1]+40, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b2minus=cp5.addButton("a2M", 0, width-400, axisLoc[1]+40, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");
  b3plus=cp5.addButton("a3P", 0, width-400+330, axisLoc[1]+80, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b3minus=cp5.addButton("a3M", 0, width-400, axisLoc[1]+80, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");
  b4plus=cp5.addButton("a4P", 0, width-400+330, axisLoc[1]+120, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b4minus=cp5.addButton("a4M", 0, width-400, axisLoc[1]+120, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");
  b5plus=cp5.addButton("a5P", 0, width-400+330, axisLoc[1]+160, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b5minus=cp5.addButton("a5M", 0, width-400, axisLoc[1]+160, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");
  b6plus=cp5.addButton("a6P", 0, width-400+330, axisLoc[1]+200, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("+");
  b6minus=cp5.addButton("a6M", 0, width-400, axisLoc[1]+200, 20, 20).setColorBackground(color(0, 0, 255)).setLabel("-");

  //------------------------------------------------------------------------------------------------cue模式按鈕SetCue------------------------------------------------------------------------------------------------
  cSetControlQ=cp5.addButton("SetCue")
    .setLabel("Set/Insert Cue")
    .setPosition(30, height-200)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("SetCue")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;
  //------------------------------------------------------------------------------------------------cue模式按鈕DeleteCue------------------------------------------------------------------------------------------------
  cSetDeleteQ=cp5.addButton("DeleteCue")
    .setLabel("Delete Cue")
    .setPosition(135, height-200)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("DeleteCue")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;
  //------------------------------------------------------------------------------------------------cue模式按鈕ModifyCue------------------------------------------------------------------------------------------------
  cSetModifyQ=cp5.addButton("ModifyCue")
    .setLabel("Modify Cue")
    .setPosition(240, height-200)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("ModifyCue")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;

  //------------------------------------------------------------------------------------------------cue模式按鈕NewScript------------------------------------------------------------------------------------------------
  cNew=cp5.addButton("NewScript")
    .setLabel("New Script")
    .setPosition(30, height-155)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("NewScript")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;

  //------------------------------------------------------------------------------------------------cue模式按鈕SaveScript------------------------------------------------------------------------------------------------
  cSave=cp5.addButton("SaveScript")
    .setLabel("Save Script")
    .setPosition(135, height-155)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("SaveScript")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;
  //------------------------------------------------------------------------------------------------cue模式按鈕LoadScript------------------------------------------------------------------------------------------------
  cLoad=cp5.addButton("LoadScript")
    .setLabel("Load Script")
    .setPosition(240, height-155)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("LoadScript")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;
  //------------------------------------------------------------------------------------------------cue模式按鈕"PreviewScript"------------------------------------------------------------------------------------------------
  cPreview=cp5.addButton("PreviewScript")
    .setLabel("Preview Script")
    .setPosition(345, height-155)
    .setSize(105, 40)
    .setFont(createFont("Arial", 10))
    ;
  cp5.getController("PreviewScript")
    .getCaptionLabel()
    .toUpperCase(false)
    .align(ControlP5.CENTER, ControlP5.CENTER)
    .setPaddingX(0)
    ;
  //------------------------------------------------------------------------------------------------cue模式按鈕Keyin秒數------------------------------------------------------------------------------------------------
  secondDua =cp5.addTextfield("SecondDuation")
    .setLabel("Second")
    .setPosition(345, height-200)
    .setSize(105, 20)
    .setColor(color(255))
    .align(110, 110, 110, 100)
    .setAutoClear(false)
    .keepFocus(true)
    .setInputFilter(2)
    .setFont(createFont("Arial", 10))
    .setColorBackground(color(37, 83, 89))
    ;
  cp5.get(Textfield.class, "SecondDuation").getCaptionLabel().align(ControlP5.CENTER, ControlP5.BOTTOM_OUTSIDE).setPaddingX(0).toUpperCase(false);
  //-------------------------------------------------------------------------------------------------REALTIME按鈕-------------------------------------------------------------------------------------------------
  rTB =cp5.addButton("realTimeB")
    .setValue(0)
    .setPosition(0, height-30)
    .setSize(30, 30)
    .setFont(cf1)
    .setLabel("R")
    .setColorActive(color(134, 193, 102))
    .setColorLabel(color(134, 193, 102))
    .setColorForeground(color(120))
    .setColorBackground(color(208, 16, 76))
    ;
  //-------------------------------------------------------------------------------------------------回HOME按鈕-------------------------------------------------------------------------------------------------
  bHB =cp5.addButton("backHomeB")
    .setValue(0)
    .setPosition(30, height-30)
    .setSize(30, 30)
    .setFont(cf1)
    .setLabel("H")
    .setColorActive(color(134, 193, 102))
    .setColorLabel(color(134, 193, 102))
    .setColorForeground(color(120))
    .setColorBackground(color(208, 16, 76))
    ;

  //-------------------------------------------------------------------------------------------------模式切換-------------------------------------------------------------------------------------------------
  r1 = cp5.addButtonBar("ModeBar")
    .setPosition(160, height-30)
    .setSize(300, 30)
    .setFont(cf2)
    .setColorForeground(color(120))
    .setColorActive(color(134, 193, 102))
    .setColorValue(color(208, 16, 76))
    .addItems(split("JOG OSC SCRIPT Cue DEBUG", " "))
    ;
  //-------------------------------------------------------------------------------------------------TCP連接-------------------------------------------------------------------------------------------------
  HiwinConnectionCheck = cp5.addIcon("HCC", 10)
    .setPosition(width-285, height-25)
    .setSize(20, 20)
    .setRoundedCorners(20)
    .setFont(createFont("fontawesome-webfont.ttf", 12))
    .setFontIcons(#00f205, #00f204)
    .setColorActive(color(134, 193, 102))
    .setColorForeground(color(255, 0, 0))
    .setColorBackground(color(208, 16, 76))
    .setSwitch(true)
    //.hideBackground()
    ;
  //-------------------------------------------------------------------------------------------------Servo開關-------------------------------------------------------------------------------------------------
  ServoCheck = cp5.addIcon("SVC", 10)
    .setPosition(width-380, height-25)
    .setSize(20, 20)
    .setRoundedCorners(20)
    .setFont(createFont("fontawesome-webfont.ttf", 12))
    .setFontIcons(#00f205, #00f204)
    .setColorActive(color(134, 193, 102))
    .setColorForeground(color(255, 0, 0))
    .setColorBackground(color(208, 16, 76))
    .setSwitch(true)
    //.hideBackground()
    ;
  //-------------------------------------------------------------------------------------------------OSC開關-------------------------------------------------------------------------------------------------
  ServoCheck = cp5.addIcon("OSCIO", 10)
    .setPosition(width-210, height-25)
    .setSize(20, 20)
    .setRoundedCorners(20)
    .setFont(createFont("fontawesome-webfont.ttf", 12))
    .setFontIcons(#00f205, #00f204)
    .setColorActive(color(134, 193, 102))
    .setColorForeground(color(255, 0, 0))
    .setColorBackground(color(208, 16, 76))
    .setSwitch(true)
    //.hideBackground()
    ;
  //-------------------------------------------------------------------------------------------------Cue表-------------------------------------------------------------------------------------------------
  cueList = cp5.addListBox("cueDD")
    .setLabel("CUE LIST")
    .setPosition(10, 25)
    .setSize(460, 750)
    .setItemHeight(30)
    .setBarHeight(30)
    .setMoveable(true)
    .setFont(createFont("", 10))
    .open();
  cueList.getCaptionLabel().toUpperCase(false);

  messageBox();
  messageBox.hide();
  //secondDua.setVisible(false);
  debugTextfield.setVisible(false);
  SendB.hide();
  //-------------------------------------------------------------------------------------------------IP+Port-------------------------------------------------------------------------------------------------

  ipTextfield = cp5.addTextfield("IPInput")
    .setLabel("IPInput")
    .setPosition(width/2+135, height-25)
    .setSize(100, 20)
    .setFocus(false)
    .setFont(createFont("Arial", 10))
    .setInputFilter(2)
    .setColorBackground(color(37, 83, 89))
    .setAutoClear(false)
    .keepFocus(false);

  portTextfield = cp5.addTextfield("PORTInput")
    .setLabel("PortInput")
    .setPosition(width/2+305, height-25)
    .setSize(40, 20)
    .setFocus(false)
    .setFont(createFont("Arial", 10))
    .setInputFilter(2)
    .setColorBackground(color(37, 83, 89))
    .setAutoClear(false)
    .keepFocus(false);

  hiwinClient.stop();
  //if (hiwinClient.active() == true) {
  //  HiwinConnectionCheck.setOn();
  //}

  LOADSAVEjson = new JSONObject();
  group1= new JSONArray();
  group2= new JSONArray();
}

void draw() {
  // println(mouseX+" "+mouseY);

  if (hiwinClient.active() == true &&  serverIsConnect == 0 ) {
    hiwinIsonline =true;
    disConnect = false;
    if (ArmAngle[0] !=0 || ArmAngle[1] !=0 || ArmAngle[2] !=0 || ArmAngle[3] !=0 || ArmAngle[4] !=0 || ArmAngle[5] !=0) {
      playTime =0;
      countTime =0;
      armRunTimeSubtraction=0;
      to1data =0;
      scripIsplaying = false;
      orderCount =1;
      runTime ="00 : 00";
      FilmSlide.setValue(0);
      backHome = true;
    }
    println("Server is connect");
    serverIsConnect = 1;
  } else if (hiwinClient.active() == false &&  serverIsConnect == 1) {
    ipTextfield.unlock();
    portTextfield.unlock();
    hiwinIsonline =false;
    disConnect = true;
    realtime = false;
    rTB.setValue(0);
    HiwinConnectionCheck.setOff();
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    println("Server is dissconnect");
    serverIsConnect = 0;
  } else if (hiwinClient==null) {
    HiwinConnectionCheck.setOff();
    hiwinClient.stop();
    println("Host is down");
  }
  // }

  if (mouseX<=(width-400-10+370) && mouseX>=(width-400-10) && mouseY>=15 && mouseY<=805) {    //JOG+Console
    cam.setActive(false);
  } else if (mouseX<=240 && mouseX>=40&&mouseY>=25 && mouseY<=225) {
    cam.setActive(false);
  } else if (mouseX<=width && mouseX>=0&&mouseY>=height-80 && mouseY<=height) {
    cam.setActive(false);
  } else if (mouseX<=460+10 && mouseX>=10) {
    cam.setActive(false);
  } else {
    cam.setActive(true);
  }


  //-------------------------------------------------------------------------------------------------畫圖-------------------------------------------------------------------------------------------------
  background(20);
  lights();
  lightSpecular(102, 102, 102);
  ambientLight(150, 150, 150);
  directionalLight(126, 126, 126, 0, 0, -1);
  //-------------------------------------------------------------------------------------------------機械手臂3D物件-------------------------------------------------------------------------------------------------
  pushMatrix();

  translate(0, 1400, 0);
  strokeWeight(1);
  stroke(255);
  fill(60);
  box(2000, 1, 2000);
  translate(0, -400, 0);
  box(500, 700, 500);

  //-------------------------------------------------------------------------------------------------底座3D-------------------------------------------------------------------------------------------------
  translate(0, -350, 0);
  rotateX(radians(270));
  s1.setFill(armColor);
  shape(s1, 0, 0);

  //-------------------------------------------------------------------------------------------------第一軸3D-------------------------------------------------------------------------------------------------
  translate(0, 0, -175);
  if (modeSelect == 5) {
    rotateZ(radians(constrain(cueArmAngle[0], -170, 170)));
  } else {
    rotateZ(radians(constrain(ArmAngle[0], -170, 170)));
  }
  s2.setFill(armColor);
  s2.setStroke(color(255));
  shape(s2, 0, 0);

  //-------------------------------------------------------------------------------------------------第二軸3D-------------------------------------------------------------------------------------------------
  translate(-100, -140, -260);
  //strokeWeight(5);
  //point(0, 0, 0);
  if (modeSelect == 5) {
    rotateX(radians(constrain(cueArmAngle[1], -150, 95)));
  } else {
    rotateX(radians(constrain(ArmAngle[1], -150, 95)));
  }
  s3.setFill(armColor);
  shape(s3, 0, 0);

  //-------------------------------------------------------------------------------------------------第三軸3D-------------------------------------------------------------------------------------------------
  translate(-50, -5, -630);
  //strokeWeight(5);
  //point(0, 0, 0);
  if (modeSelect == 5) {
    rotateX(radians(constrain(cueArmAngle[2], -85, 185)));
  } else {
    rotateX(radians(constrain(ArmAngle[2], -85, 185)));
  }
  s4.setFill(armColor);
  shape(s4, 0, 0);

  //-------------------------------------------------------------------------------------------------第四軸3D-------------------------------------------------------------------------------------------------
  translate(115, -165, -160);
  //strokeWeight(5);
  //point(0, 0, 0);
  if (modeSelect == 5) {
    rotateY(radians(constrain(cueArmAngle[3], -190, 190)));
  } else {
    rotateY(radians(constrain(ArmAngle[3], -190, 190)));
  }
  s5.setFill(armColor);
  shape(s5, 0, 0);

  //-------------------------------------------------------------------------------------------------第五軸3D-------------------------------------------------------------------------------------------------
  translate(0, -515, 0);
  //strokeWeight(5);
  //point(0, 0, 0);
  if (modeSelect == 5) {
    rotateX(radians(constrain(cueArmAngle[4], -135, 135)));
  } else {
    rotateX(radians(constrain(ArmAngle[4], -135, 135)));
  }
  s6.setFill(armColor);
  shape(s6, 0, 0);

  //-------------------------------------------------------------------------------------------------第六軸3D-------------------------------------------------------------------------------------------------
  translate(0, -80, 0);
  //strokeWeight(5);
  //point(0, 0, 0);
  if (modeSelect == 5) {
    rotateY(radians(constrain(cueArmAngle[5], -360, 360)));
  } else {
    rotateY(radians(constrain(ArmAngle[5], -360, 360)));
  }
  s7.setFill(armColor);
  shape(s7, 0, 0);
  translate(0, -22, 0);
  strokeWeight(3);
  stroke(0, 255, 0);
  line(0, 0, 0, -100, 0, 0);
  stroke(0, 0, 255);
  line(0, 0, 0, 0, -100, 0);
  stroke(255, 0, 0);
  line(0, 0, 0, 0, 0, -100);
  popMatrix();

  //-------------------------------------------------------------------------------------------------功能開始-------------------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------------------回Home-------------------------------------------------------------------------------------------------

  if (backHome == true && disConnect == false) {
    realtime = false;
    if (ArmAngle[0] !=0 || ArmAngle[1] !=0 || ArmAngle[2] !=0 || ArmAngle[3] !=0 || ArmAngle[4] !=0 || ArmAngle[5] !=0) {
      if (ArmAngle[0] > 1) {
        ArmAngle[0] -= 0.1;
      } else if (ArmAngle[0] < 1) {
        ArmAngle[0] += 0.1;
      }
      if (ArmAngle[0] <= 1 && ArmAngle[0] >= -1) {
        ArmAngle[0] =0;
        cp5.getController("axis_1").setValue(0);
        if (ArmAngle[1]>1) {
          ArmAngle[1] -= 0.1;
        } else if (ArmAngle[1]<1) {
          ArmAngle[1] += 0.1;
        }
        if (ArmAngle[1] <= 1 && ArmAngle[1] >= -1) {
          ArmAngle[1] =0;
          cp5.getController("axis_2").setValue(0);
          if (ArmAngle[2]>1) {
            ArmAngle[2] -= 0.1;
          } else if (ArmAngle[2]<1) {
            ArmAngle[2] += 0.1;
          }
          if (ArmAngle[2] <= 1 && ArmAngle[2] >= -1) {
            ArmAngle[2] =0;
            cp5.getController("axis_3").setValue(0);
            if (ArmAngle[3]>1) {
              ArmAngle[3] -= 0.1;
            } else if (ArmAngle[3]<1) {
              ArmAngle[3] += 0.1;
            }
            if ( ArmAngle[3] <= 1 && ArmAngle[3] >= -1) {
              ArmAngle[3] =0;
              cp5.getController("axis_4").setValue(0);
              if (ArmAngle[4]>1) {
                ArmAngle[4] -= 0.1;
              } else if (ArmAngle[4]<1) {
                ArmAngle[4] += 0.1;
              }
              if (ArmAngle[4] <= 1 && ArmAngle[4] >= -1) {
                ArmAngle[4] =0;
                cp5.getController("axis_5").setValue(0);
                if (ArmAngle[5]>1) {
                  ArmAngle[5] -= 0.1;
                } else if (ArmAngle[5]<1) {
                  ArmAngle[5] += 0.1;
                }
                if (ArmAngle[5] <= 1 && ArmAngle[5] >= -1) {
                  ArmAngle[5] =0;
                  cp5.getController("axis_6").setValue(0);
                  if (ArmAngle[0] ==0 && ArmAngle[1] ==0 && ArmAngle[2] ==0 && ArmAngle[3] ==0 && ArmAngle[4] ==0 && ArmAngle[5] ==0 && modeSelect == 1) {
                    for (int x=0; x<=5; x++) {
                      ArmAngle[x] =0;
                    }
                    println("Finish to back home");
                    modeSafty = 1;
                    backHome = false;
                  } else if (ArmAngle[0] ==0 && ArmAngle[1] ==0 && ArmAngle[2] ==0 && ArmAngle[3] ==0 && ArmAngle[4] ==0 && ArmAngle[5] ==0 && modeSelect == 3) {
                    for (int x=0; x<=5; x++) {
                      ArmAngle[x] =0;
                    }
                    println("Finish to back home");
                    modeSafty = 1;
                    backHome = false;
                  } else if (ArmAngle[0] == 0 && ArmAngle[1] == 0 && ArmAngle[2] == 0&& ArmAngle[3] == 0 && ArmAngle[4] == 0 && ArmAngle[5] == 0&& modeSelect == 2) {
                    println("Finish to back home");
                    OSCsafeCheck = 0;
                    backHome = false;
                  }
                }
              }
            }
          }
        }
      }
      sendingData(ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
    } else {
      modeSafty = 1;
      backHome = false;
    }
  } else {
  }


  //-------------------------------------------------------------------------------------------------Realtime-------------------------------------------------------------------------------------------------

  if (realtime == true && disConnect == false) {
    if (modeSelect ==1 &&  modeSafty ==0) {
      if (ArmAngle[0] != 0 || ArmAngle[1] != 0 || ArmAngle[2] != 0 || ArmAngle[3] != 0 || ArmAngle[4] != 0 || ArmAngle[5] != 0 ) {
        backHome = true;
      } else {
        backHome = true;
      }
    } else if (modeSelect ==1 && modeSafty == 1) {
      b1plus.unlock();
      b1minus.unlock();
      b2plus.unlock();
      b2minus.unlock();
      b3plus.unlock();
      b3minus.unlock();
      b4plus.unlock();
      b4minus.unlock();
      b5plus.unlock();
      b5minus.unlock();
      b6plus.unlock();
      b6minus.unlock();
      sendingData(ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
    } else if (modeSelect ==2  &&  modeSafty ==0) {
      if (ArmAngle[0] != 0 || ArmAngle[1] != 0 || ArmAngle[2] != 0 || ArmAngle[3] != 0 || ArmAngle[4] != 0 || ArmAngle[5] != 0) {
        backHome = true;
      } else {
      }
    } else if (modeSelect ==2 && modeSafty == 1) {
      sendingData(ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
    } else if (modeSelect ==3  &&  modeSafty ==0) {
      if (ArmAngle[0] != 0 || ArmAngle[1] != 0 || ArmAngle[2] != 0 || ArmAngle[3] != 0 || ArmAngle[4] != 0 || ArmAngle[5] != 0) {
        backHome = true;
      } else {
        backHome = true;
      }
    } else if (modeSelect ==3 && modeSafty == 1 ) {//到第一個frame
      if (to1data ==1) {
        if (ArmAngle[0] != jsonInitAngle[0]|| ArmAngle[1] !=jsonInitAngle[1]|| ArmAngle[2] !=jsonInitAngle[2] || ArmAngle[3] !=jsonInitAngle[3] || ArmAngle[4] !=jsonInitAngle[4] || ArmAngle[5] !=jsonInitAngle[5]) {
          if (ArmAngle[0] > jsonInitAngle[0]) {
            ArmAngle[0] -= 0.1;
          } else if (ArmAngle[0] < jsonInitAngle[0]) {
            ArmAngle[0] += 0.1;
          }
          if (abs(jsonInitAngle[0] -ArmAngle[0]) < 1) {
            ArmAngle[0] =jsonInitAngle[0];

            if (ArmAngle[1]>jsonInitAngle[1]) {
              ArmAngle[1] -= 0.1;
            } else if (ArmAngle[1]<jsonInitAngle[1]) {
              ArmAngle[1] += 0.1;
            }
            if (abs(jsonInitAngle[1] - ArmAngle[1]) < 1) {
              ArmAngle[1] =jsonInitAngle[1];
              if (ArmAngle[2]>jsonInitAngle[2]) {
                ArmAngle[2] -= 0.1;
              } else if (ArmAngle[2]<jsonInitAngle[2]) {
                ArmAngle[2] += 0.1;
              }
              if (abs(jsonInitAngle[2] - ArmAngle[2]) < 1) {
                ArmAngle[2] =jsonInitAngle[2];
                if (ArmAngle[3]>jsonInitAngle[3]) {
                  ArmAngle[3] -= 0.1;
                } else if (ArmAngle[3]<jsonInitAngle[3]) {
                  ArmAngle[3] += 0.1;
                }
                if (abs(jsonInitAngle[3] - ArmAngle[3]) < 1) {
                  ArmAngle[3] =jsonInitAngle[3];
                  if (ArmAngle[4]>jsonInitAngle[4]) {
                    ArmAngle[4] -= 0.1;
                  } else if (ArmAngle[4]<jsonInitAngle[4]) {
                    ArmAngle[4] += 0.1;
                  }
                  if (abs(jsonInitAngle[4] - ArmAngle[4]) < 1) {
                    ArmAngle[4] =jsonInitAngle[4];
                    if (ArmAngle[5]>jsonInitAngle[5]) {
                      ArmAngle[5] -= 0.1;
                    } else if (ArmAngle[5]<jsonInitAngle[5]) {
                      ArmAngle[5] += 0.1;
                    }
                    if (abs(jsonInitAngle[5] - ArmAngle[5]) < 1) {
                      ArmAngle[5] =jsonInitAngle[5];
                      if (ArmAngle[0] ==jsonInitAngle[0] && ArmAngle[1] ==jsonInitAngle[1] && ArmAngle[2] ==jsonInitAngle[2] && ArmAngle[3] ==jsonInitAngle[3] && ArmAngle[4] ==jsonInitAngle[4] && ArmAngle[5] ==jsonInitAngle[5]) {
                        println("Finish to the first point");
                        to1data = 2;
                      }
                    }
                  }
                }
              }
            }
          }
        }
        sendingData(ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
      } else if (to1data == 2) {
        if (scripIsplaying ==true) {
          if (playModeSelect == 0) {
            countTime = millis(); //記住一個時間
            playModeSelect =1;
            println("Now is Playing");
            FilmSlide.lock();
            speedSlider.lock();
          }
          if (playModeSelect == 1) {
            playTime = millis();
            runTime = nf(int((playTime - countTime)/1000/60), 2)+" : "+nf(int((playTime - countTime)/1000%60), 2);

            JSONObject armCont = Armjson.getJSONObject(orderCount-1);
            float armRunTime = armCont.getFloat("time");
            JSONObject axisInfo = armCont.getJSONObject("angles");
            for (int x = 0; x<6; x++) {
              jsonPArmAngle[x] =axisInfo.getFloat("J"+(x+1));
            }

            JSONObject armCont2 = Armjson.getJSONObject(orderCount);
            float armRunTime2 = armCont2.getFloat("time");
            JSONObject axisInfo2 = armCont2.getJSONObject("angles");
            for (int x = 0; x<6; x++) {
              jsonArmAngle[x] =axisInfo2.getFloat("J"+(x+1));
            }

            for (int x = 0; x<6; x++) {  //走多少
              ArmAngleSubtraction[x] =jsonArmAngle[x]-jsonPArmAngle[x];
            }

            armRunTimeSubtraction = (armRunTime2*1000 -armRunTime*1000)/(float(playSpeedpercent)/100);  //走多久時間


            int CCtime = playTime - countTime;
            if (CCtime < (armRunTime2*1000)/(float(playSpeedpercent)/100)) {
              for (int x = 0; x<6; x++) {
                ArmAngle[x] =  jsonPArmAngle[x]+ (ArmAngleSubtraction[x]/armRunTimeSubtraction)*(CCtime-((armRunTime*1000)/(float(playSpeedpercent)/100)));
              }
              FilmSlide.setValue(orderCount);
              sendingData(ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
            } else if (CCtime >= (armRunTime2*1000)/(float(playSpeedpercent)/100)) {
              println(orderCount+1+". A1 : "+jsonArmAngle[0]+", A2 : "+jsonArmAngle[1]+", A3 : "+jsonArmAngle[2]+", A4 : "+jsonArmAngle[3]+", A5 : "+jsonArmAngle[4]+", A6 : "+jsonArmAngle[5]);
              orderCount++;
            }

            if (orderCount == armJsonDataValue) {
              playTime =0;
              countTime =0;
              armRunTimeSubtraction=0;
              to1data =0;
              FilmSlide.unlock();
              speedSlider.unlock();
              Scro1.unlock();
              println("End the Show");
              playModeSelect =0;
              scripIsplaying = false;
              orderCount =1;
              backHome =true;
            }
          }
        }
      }
    }
  } else {
    if (modeSelect == 1) {
      b1plus.lock();
      b1minus.lock();
      b2plus.lock();
      b2minus.lock();
      b3plus.lock();
      b3minus.lock();
      b4plus.lock();
      b4minus.lock();
      b5plus.lock();
      b5minus.lock();
      b6plus.lock();
      b6minus.lock();
    }
  }

  //-------------------------------------------------------------------------------------------------Cue模式播放-------------------------------------------------------------------------------------------------

  if ( modeSelect == 5 && JsonPreview ==true) {
    if (JsonCueisPlaying==0) {
      JsonshowRuntime =millis();
      JsonCueisPlaying =1;
    } else if (JsonCueisPlaying==1) {
      if (listBoxisSelect==true) {
        JsonorderCount = mouseSelectItem;
      } else {
        JsonorderCount=0;
      }

      JsonPlayStart = millis();
      jCueP = cueList.getItem(JsonorderCount).get("text").toString().substring(0, (cueList.getItem(JsonorderCount).get("text").toString().indexOf(": A1_")));
      jSA1P = cueList.getItem(JsonorderCount).get("text").toString().substring((cueList.getItem(JsonorderCount).get("text").toString().indexOf("A1_"))+3, (cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A2_")));
      jSA2P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A2_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A3_"));
      jSA3P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A3_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A4_"));
      jSA4P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A4_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A5_"));
      jSA5P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A5_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A6_"));
      jSA6P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A6_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", S_"));
      jcueTimeP = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("S_")+2);
      cueArmAngle[0] =  Float.parseFloat(jSA1P);
      cueArmAngle[1] =  Float.parseFloat(jSA2P);
      cueArmAngle[2] =  Float.parseFloat(jSA3P);
      cueArmAngle[3] =  Float.parseFloat(jSA4P);
      cueArmAngle[4] =  Float.parseFloat(jSA5P);
      cueArmAngle[5] =  Float.parseFloat(jSA6P);

      JsonCueisPlaying=2;
      CColor c = new CColor();
      c.setBackground(color(203, 27, 65, 100));
      cp5.get(ListBox.class, "cueDD").getItem(JsonorderCount).put("color", c);
      println("Now is Previewing");
      println(jCueP+" Finished");
    } else if (JsonCueisPlaying== 2) {
      CColor c = new CColor();
      c.setBackground(color(155, 110, 35, 100));
      cp5.get(ListBox.class, "cueDD").getItem(JsonorderCount+1).put("color", c);
      JsonPlayStep =millis();
      JsonCountTime = JsonPlayStep - JsonPlayStart;
      if (listBoxisSelect==false || mouseSelectItem == 0) {
        runTime = nf(int((millis() - JsonshowRuntime)/1000/60), 2)+" : "+nf(int((millis() - JsonshowRuntime)/1000%60), 2);
      }
      jCue = cueList.getItem(JsonorderCount+1).get("text").toString().substring(0, (cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(": A1_")));
      jSA1 = cueList.getItem(JsonorderCount+1).get("text").toString().substring((cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A1_"))+3, (cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", A2_")));
      jSA2 = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A2_")+3, cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", A3_"));
      jSA3 = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A3_")+3, cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", A4_"));
      jSA4 = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A4_")+3, cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", A5_"));
      jSA5 = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A5_")+3, cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", A6_"));
      jSA6 = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("A6_")+3, cueList.getItem(JsonorderCount+1).get("text").toString().indexOf(", S_"));
      jcueTime = cueList.getItem(JsonorderCount+1).get("text").toString().substring(cueList.getItem(JsonorderCount+1).get("text").toString().indexOf("S_")+2);

      jCueP = cueList.getItem(JsonorderCount).get("text").toString().substring(0, (cueList.getItem(JsonorderCount).get("text").toString().indexOf(": A1_")));
      jSA1P = cueList.getItem(JsonorderCount).get("text").toString().substring((cueList.getItem(JsonorderCount).get("text").toString().indexOf("A1_"))+3, (cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A2_")));
      jSA2P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A2_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A3_"));
      jSA3P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A3_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A4_"));
      jSA4P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A4_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A5_"));
      jSA5P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A5_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", A6_"));
      jSA6P = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("A6_")+3, cueList.getItem(JsonorderCount).get("text").toString().indexOf(", S_"));
      jcueTimeP = cueList.getItem(JsonorderCount).get("text").toString().substring(cueList.getItem(JsonorderCount).get("text").toString().indexOf("S_")+2);

      float JsonCueTime = Float.parseFloat(jcueTime);
      // float JsonCueTimeP = Float.parseFloat(jcueTimeP);

      CueAngle[0] = Float.parseFloat(jSA1);
      CueAngle[1] = Float.parseFloat(jSA2);
      CueAngle[2] = Float.parseFloat(jSA3);
      CueAngle[3] = Float.parseFloat(jSA4);
      CueAngle[4] = Float.parseFloat(jSA5);
      CueAngle[5] = Float.parseFloat(jSA6);

      CueAngleP[0] = Float.parseFloat(jSA1P);
      CueAngleP[1] = Float.parseFloat(jSA2P);
      CueAngleP[2] = Float.parseFloat(jSA3P);
      CueAngleP[3] = Float.parseFloat(jSA4P);
      CueAngleP[4] = Float.parseFloat(jSA5P);
      CueAngleP[5] = Float.parseFloat(jSA6P);

      ;   //走多少時間

      for (int x = 0; x<6; x++) {
        CueArmAngleSubtraction[x] =  CueAngle[x] - CueAngleP[x];  //走多少位移
      }

      if (JsonCountTime < JsonCueTime*1000) {
        sli1.setValue(CueAngleP[0]+((CueArmAngleSubtraction[0])*(JsonCountTime/JsonCueTime/1000)));
        sli2.setValue(CueAngleP[1]+((CueArmAngleSubtraction[1])*(JsonCountTime/JsonCueTime/1000)));
        sli3.setValue(CueAngleP[2]+((CueArmAngleSubtraction[2])*(JsonCountTime/JsonCueTime/1000)));
        sli4.setValue(CueAngleP[3]+((CueArmAngleSubtraction[3])*(JsonCountTime/JsonCueTime/1000)));
        sli5.setValue(CueAngleP[4]+((CueArmAngleSubtraction[4])*(JsonCountTime/JsonCueTime/1000)));
        sli6.setValue(CueAngleP[5]+((CueArmAngleSubtraction[5])*(JsonCountTime/JsonCueTime/1000)));
      } else if (JsonCountTime >= JsonCueTime*1000) {
        c.setBackground(color(203, 27, 65, 100));
        cp5.get(ListBox.class, "cueDD").getItem(JsonorderCount+1).put("color", c);
        JsonPlayStart = millis();
        JsonorderCount++;
        println(jCue+" Finished");
      }
      if (JsonorderCount ==  CueCOUNT-2) {
        JsonPreview =false;
        JsonPlayStep =0;
        for (int x = 0; x<CueCOUNT-1; x++) {
          c.setBackground(color(0, 45, 90, 80));
          cp5.get(ListBox.class, "cueDD").getItem(x).put("color", c);
        }
        cPreview.setLabel("Preview Script");
        JsonCueisPlaying=0;
      }
    }
  }


  //-------------------------------------------------------------------------------------------------UI介面-------------------------------------------------------------------------------------------------
  cam.beginHUD();

  strokeWeight(0);
  fill(0, 255);
  rectMode(CORNER);
  rect(0, height-30, width, height-30);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(18);
  text("Console", width-410+185, axisLoc[1]+255);                            //Console
  fill(0, 70);
  rect(width-410, 275, 380, 30);
  fill(255);

  text("fps : " + nfc(frameRate, 2), width-50, height-15);                   //FPS

  textAlign(LEFT, CENTER);
  if (modeSelect ==4) {
    fill(208, 16, 76);
  } else {
    fill(255);
  }
  text("MODE : ", 100, height-15);                                           //Mode

  text("HIWIN IP : ", width/2+50, height-15);                               //HIWINIP
  text("PORT : ", width/2+245, height-15);                                   //HIWINPort
  textAlign(CENTER, CENTER);
  text("HIWIN : ", width-320, height-15);                                    //HIWIN
  text("SERVO : ", width-415, height-15);                                    //Servo
  text("OSC : ", width-235, height-15);                                      //OSC
  text("OSC IO : ", width-145, height-15);                                      //OSC
  textAlign(CENTER, CENTER);
  //if (realtime ==true) {
  //  fill(0, 255, 0);
  //} else {
  //  fill(255, 0, 0);
  //}
  //strokeWeight(1);
  //stroke(255);
  //rect(0, height-30, 30, 30);
  //textAlign(CENTER, CENTER);
  //if (realtime ==true) {
  //  fill(255, 0, 0);
  //} else {
  //  fill(0, 255, 0);
  //}
  //textSize(18);
  //text("R", 15, height-15);                                               //realTime

  //  if (backHome ==true) {
  //    fill(0, 255, 0);
  //  } else {
  //    fill(255, 0, 0);
  //  }

  //  rect(30, height-30, 30, 30);
  //  textAlign(CENTER, CENTER);
  //  if (backHome==false) {
  //    fill(0, 255, 0);
  //  } else if (backHome==true) {
  //    fill(255, 0, 0);
  //  }
  //  text("H", 45, height-15);                                               //toHome
  if (OSCSig==true) {
    fill(0, 255, 0);
  } else if (OSCSig==false) {
    fill(255, 0, 0);
  }
  stroke(255);
  strokeWeight(1.2);
  ellipseMode(CENTER);
  circle(width-102, height-14, 12);                                         //OSC Light


  //if (hiwinIsonline==true) {
  //  fill(0, 255, 0);
  //} else if (hiwinIsonline==false) {
  //  fill(255, 0, 0);
  //}
  // ellipseMode(CENTER);
  // circle(width-190, height-14, 10);                                  //Hiwin Connection Light

  if (modeSelect == 2) {
    fill(255, 255, 255, 10);
    rect(30, height/2-80, 260, 320);
    fill(255);
    textAlign(LEFT, CENTER);
    text("OSC Message guide line :", 50, height/2-60);
    text("    Axis 1 dregee : /A1_V float", 50, height/2-40);
    text("    Axis 2 dregee : /A2_V float", 50, height/2-20);
    text("    Axis 3 dregee : /A3_V float", 50, height/2);
    text("    Axis 4 dregee : /A4_V float", 50, height/2+20);
    text("    Axis 5 dregee : /A5_V float", 50, height/2+40);
    text("    Axis 6 dregee : /A6_V float", 50, height/2+60);
    text("Angle Limit :", 50, height/2+100);
    text("    Axis 1 dregee : -170 to 170", 50, height/2+120);
    text("    Axis 2 dregee : -150 to   95", 50, height/2+140);
    text("    Axis 3 dregee :   -85 to 185", 50, height/2+160);
    text("    Axis 4 dregee : -190 to 190", 50, height/2+180);
    text("    Axis 5 dregee : -135 to 135", 50, height/2+200);
    text("    Axis 5 dregee : -360 to 360", 50, height/2+220);

    textAlign(CENTER, CENTER);
  }

  if (modeSelect == 5 && backHome == false) {
    for (int x=0; x<=5; x++) {
      cueArmAngle[x]=cp5.getValue("axis_"+str(x+1));
    }
  }
  if (modeSelect == 2 && OSCsafeCheck == 1) {
    fill(255);
    textAlign(LEFT, CENTER);
    println("Please Send the OSC Signal to '0' and send it again");
  } else if (modeSelect == 2 &&OSCIOisON ==true && OSCSig == true) {
    if (frameCount%1==0) {
      println("OSC Message\n A1 : "+ nfc(ArmAngle[0], 2)+", A2 : "+ nfc(ArmAngle[1], 2)+", A3 : "+ nfc(ArmAngle[2], 2)+", A4 : "+ nfc(ArmAngle[3], 2)+", A5 : "+ nfc(ArmAngle[4], 2)+", A6 : "+ nfc(ArmAngle[5], 2));
      OSCSig = false;
    }
  }


  if (debugMode == false) {
    debugTextfield.setVisible(false);
    SendB.hide();
  } else {
    debugTextfield.setVisible(true);
    SendB.show();
  }
  if (modeSelect == 1 || modeSelect == 5) {
    noStroke();
    fill(150, 150, 150, 200);
    rect(width-400-10, axisLoc[1]-20, 370, 260);
    sli1.show();
    sli2.show();
    sli3.show();
    sli4.show();
    sli5.show();
    sli6.show();
    b1plus.show();
    b1minus.show();
    b2plus.show();
    b2minus.show();
    b3plus.show();
    b3minus.show();
    b4plus.show();
    b4minus.show();
    b5plus.show();
    b5minus.show();
    b6plus.show();
    b6minus.show();
  } else {
    sli1.hide();
    sli2.hide();
    sli3.hide();
    sli4.hide();
    sli5.hide();
    sli6.hide();
    b1plus.hide();
    b1minus.hide();
    b2plus.hide();
    b2minus.hide();
    b3plus.hide();
    b3minus.hide();
    b4plus.hide();
    b4minus.hide();
    b5plus.hide();
    b5minus.hide();
    b6plus.hide();
    b6minus.hide();
  }
  if (modeSelect == 5) {
    cueList.show();
    fill(255, 255, 255, 10);
    rect(10, 25, 460, 750);
    fill(0, 45, 90);
    rect(345, height-180, 105, 20);
    for (int x =0; x<=5; x++) {
      cp5.getController("axis_"+(x+1)).unlock();
    }
    if (listBoxisSelect==false|| mouseSelectItem == 0) {
      if (JsonCueisPlaying ==2) {
        fill(255);
        text("Time : "+runTime, width/2, height-45);
      }
    }
    secondDua.show();
    cSetControlQ.show();
    cSetDeleteQ.show();
    cSetModifyQ.show();
    cNew.show();
    cSave.show();
    cLoad.show();
    cPreview.show();
    b1plus.unlock();
    b1minus.unlock();
    b2plus.unlock();
    b2minus.unlock();
    b3plus.unlock();
    b3minus.unlock();
    b4plus.unlock();
    b4minus.unlock();
    b5plus.unlock();
    b5minus.unlock();
    b6plus.unlock();
    b6minus.unlock();


    if (OSCIOisON ==true && OSCSig == true) {
      if (frameCount%1==0) {
        println("OSC Message\n A1 : "+ nfc(cueArmAngle[0], 2)+", A2 : "+ nfc(cueArmAngle[1], 2)+", A3 : "+ nfc(cueArmAngle[2], 2)+", A4 : "+ nfc(cueArmAngle[3], 2)+", A5 : "+ nfc(cueArmAngle[4], 2)+", A6 : "+ nfc(cueArmAngle[5], 2));
        OSCSig = false;
      }
    }
  } else {
    cueList.hide();
    for (int x =0; x<=5; x++) {
      cp5.getController("axis_"+(x+1)).lock();
    }
    secondDua.hide();
    cSetControlQ.hide();
    cSetDeleteQ.hide();
    cSetModifyQ.hide();
    cNew.hide();
    cSave.hide();
    cLoad.hide();
    cPreview.hide();
  }

  if (realtime == true) {
    rTB.setColorLabel(color(255, 0, 0))
      .setColorForeground(color(120))
      .setColorBackground(color(0, 255, 0));
  } else {
    rTB.setColorLabel(color(0, 255, 0))
      .setColorForeground(color(120))
      .setColorBackground(color(255, 0, 0));
  }

  if (backHome == true) {
    bHB.setColorLabel(color(255, 0, 0))
      .setColorForeground(color(120))
      .setColorBackground(color(0, 255, 0));
  } else {
    bHB.setColorLabel(color(0, 255, 0))
      .setColorForeground(color(120))
      .setColorBackground(color(255, 0, 0));
  }

  if (modeSelect == 3) {
    fill(0, 45, 90);
    noStroke();
    rect(0, height-80, width, 50);
  }

  cp5.draw();
  if (modeSelect == 3) {
    FilmSlide.setVisible(true);
    speedSlider.setVisible(true);
    playB.show();
    stopB.show();
    Scro1.show();
    fill(255);
    if (playModeSelect == 1) {
      text("Time : "+runTime, width/2, height-45);
    }
  } else {
    FilmSlide.setVisible(false);
    speedSlider.setVisible(false);
    playB.hide();
    stopB.hide();
    Scro1.hide();
  }


  cam.endHUD();
  //-------------------------------------------------------------------------------------------------讀取檔案-------------------------------------------------------------------------------------------------

  if (modeSelect ==5 &&JsonPreview ==false) {
    if (loadFileS==true) {
      cueList.clear();
      LOADSAVEjson = loadJSONObject(loadJsonFilePath);
      LArmjson = LOADSAVEjson.getJSONArray("jointsData");  //Armjson.size()資料數量
      LarmJsonDataValue = LArmjson.size();
      for (int x =0; x<LarmJsonDataValue; x++) {
        JSONObject LarmOrder = LArmjson.getJSONObject(x);
        JSONObject LarmOrderBack = new JSONObject();

        if (x<LarmJsonDataValue && x!=0) {
          LarmOrderBack = LArmjson.getJSONObject(x-1);
        } else if (x == 0) {
          LarmOrderBack = LArmjson.getJSONObject(x);
        }
        Float LarmRunTime = LarmOrder.getFloat("time") - LarmOrderBack.getFloat("time");
        JSONObject LaxisInfo = LarmOrder.getJSONObject("angles");
        cueList.addItem("Cue "+str(x+1)+" : A1_"+nfc(LaxisInfo.getFloat("J1"), 2)+", A2_"+nfc(LaxisInfo.getFloat("J2"), 2)+", A3_"+nfc(LaxisInfo.getFloat("J3"), 2)+", A4_"+nfc(LaxisInfo.getFloat("J4"), 2)+", A5_"+nfc(LaxisInfo.getFloat("J5"), 2)+", A6_"+nfc(LaxisInfo.getFloat("J6"), 2)+", S_"+nfc(LarmRunTime, 2), CueCOUNT);
      }
      CueCOUNT = LarmJsonDataValue+1;
      CColor c = new CColor();
      for (int x = 0; x<LarmJsonDataValue; x++) {
        c.setBackground(color(0, 45, 90, 80));
        cp5.get(ListBox.class, "cueDD").getItem(x).put("color", c);
      }
      loadFileS =false;
    }
    //-------------------------------------------------------------------------------------------------儲存檔案-------------------------------------------------------------------------------------------------

    if (saveFileS==1) {
      float TiCount =0;
      for (int x = 0; x<CueCOUNT; x++) {
        JSONObject dd = new JSONObject();
        JSONObject JsonArmAngle=new JSONObject();
        // String sJCue = cueList.getItem(x).get("text").toString().substring(0, (cueList.getItem(x).get("text").toString().indexOf(": A1_")));
        String sJSA1 = cueList.getItem(x).get("text").toString().substring((cueList.getItem(x).get("text").toString().indexOf("A1_"))+3, (cueList.getItem(x).get("text").toString().indexOf(", A2_")));
        String sJSA2 = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("A2_")+3, cueList.getItem(x).get("text").toString().indexOf(", A3_"));
        String sJSA3 = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("A3_")+3, cueList.getItem(x).get("text").toString().indexOf(", A4_"));
        String sJSA4 = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("A4_")+3, cueList.getItem(x).get("text").toString().indexOf(", A5_"));
        String sJSA5 = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("A5_")+3, cueList.getItem(x).get("text").toString().indexOf(", A6_"));
        String sJSA6 = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("A6_")+3, cueList.getItem(x).get("text").toString().indexOf(", S_"));

        String sJcueTime = cueList.getItem(x).get("text").toString().substring(cueList.getItem(x).get("text").toString().indexOf("S_")+2);
        float Ti = Float.parseFloat(sJcueTime.trim());
        if (x == 0) {
          TiCount = Ti;
        } else {
          TiCount = TiCount + Ti ;
        }
        JsonArmAngle.setFloat("J1", Float.parseFloat(sJSA1.trim()));
        JsonArmAngle.setFloat("J2", Float.parseFloat(sJSA2.trim()));
        JsonArmAngle.setFloat("J3", Float.parseFloat(sJSA3.trim()));
        JsonArmAngle.setFloat("J4", Float.parseFloat(sJSA4.trim()));
        JsonArmAngle.setFloat("J5", Float.parseFloat(sJSA5.trim()));
        JsonArmAngle.setFloat("J6", Float.parseFloat(sJSA6.trim()));
        //println(Float.parseFloat(sJSA1.trim()));
        dd.setFloat("time", TiCount);
        dd.setString("group", "default");
        dd.setJSONObject("angles", JsonArmAngle);
        group2.setJSONObject(x, dd);
      }
      LOADSAVEjson.setJSONArray("groups", group1);
      LOADSAVEjson.setJSONArray("jointsData", group2);
      saveFileS=2;
    } else if (saveFileS==2) {
      selectOutput("Select a file to write to:", "fileSelectedsave");
      saveFileS=0;
    }
  }
  if (cueList.isMousePressed()==true) {
    listBoxisSelect = true;
  }
  if (insertCheck == true) {
    insertCheck =false;
  }
  OSCSig = false;
}

CameraState state;


//-------------------------------------------------------------------------------------------------OSC控制-------------------------------------------------------------------------------------------------

void oscEvent(OscMessage theOscMessage) {

  //println(theOscMessage.addrPattern()+" "+theOscMessage.get(0).floatValue());
  if (theOscMessage.addrPattern().equals("/PLAY")) {
    if (modeSelect == 3) {
      OSCSig = true;
      scripIsplaying = true;
      println("OSC Message\n Script Play");
      OSCSig = false;
    } else if (modeSelect == 5) {
      if (CueCOUNT > 1) {
        if (JsonPreview ==false) {
          OSCSig = true;
          cPreview.setLabel("Stop Preview");
          JsonPreview =true;
          OSCSig = false;
        } else {
        }
      }
    }
  } else {
  }
  if (theOscMessage.addrPattern().equals("/STOP")) {
    if (modeSelect == 3) {
      OSCSig = true;
      FilmSlide.setValue(0);
      playTime =0;
      countTime =0;
      armRunTimeSubtraction=0;
      to1data =0;
      if ( scripIsplaying == true) {
        println("OSC Message\n End the Show");
      }
      scripIsplaying = false;
      playModeSelect =0;
      scripIsplaying = false;
      orderCount =1;
      backHome =true;
      println("Script Stop");
      OSCSig = false;
    } else if (modeSelect == 5) {
      cPreview.setLabel("Preview Script");
      CColor c = new CColor();
      for (int x = 0; x<CueCOUNT-1; x++) {
        c.setBackground(color(0, 45, 90, 100));
        cp5.get(ListBox.class, "cueDD").getItem(x).put("color", c);
      }
      JsonPlayStep=0;
      JsonPlayStart=0;
      JsonCountTime=0;
      JsonPreview =false;
      JsonCueisPlaying=0;
    } else {
    }
  }

  if (modeSelect == 1 ||modeSelect == 2|| modeSelect == 3 ) {
    if (theOscMessage.addrPattern().equals("/REALTIME")) {
      if (realtime == false) {
        realtime =true;
        if (modeSelect == 3) {
          Scro1.lock();
        }
        println("OSC Message\n Real time is ON");
      } else {
        realtime =false;
        if (modeSelect ==3) {
          playTime =0;
          countTime =0;
          armRunTimeSubtraction=0;
          to1data =0;
          FilmSlide.unlock();
          speedSlider.unlock();
          Scro1.unlock();
          if ( scripIsplaying == true) {
            println("End the Show");
          }
          playModeSelect =0;
          scripIsplaying = false;
          orderCount =1;
          backHome =true;
        }
        println("OSC Message\n Real time is OFF");
      }
    }
    if (theOscMessage.addrPattern().equals("/BACKHOME")) {
      backHome = true;
      println("OSC Message\n Back to home");
    }
  }
  if (OSCIOisON == true) {
    if (modeSelect == 2 && backHome == false && OSCsafeCheck == 0 && realtime == true) {
      for (int x =0; x<6; x++) {
        if (theOscMessage.addrPattern().equals("/A"+(x+1)+"_V")) {
          OSCSig = true;
          if (abs(theOscMessage.get(0).floatValue() - ArmAngle[x]) > 0.5) {
            realtime = false;
            backHome = true;
            println("Position Error !!");
          } else {
            ArmAngle[x] = theOscMessage.get(0).floatValue();
          }
        }
      }
    } else if (modeSelect == 2 && backHome == true) {
      if (ArmAngle[0] != 0 || ArmAngle[1] != 0 || ArmAngle[2] != 0|| ArmAngle[3] != 0 || ArmAngle[4] != 0 || ArmAngle[5] != 0) {
        OSCsafeCheck = 1;
      }
    }

    if (modeSelect == 5) {
      OSCSig = true;
      if (theOscMessage.addrPattern().equals("/A1_V")) {
        OSCSig = true;
        sli1.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[0], 0.1), 2).trim()));
      } else if (theOscMessage.addrPattern().equals("/A2_V")) {
        OSCSig = true;
        sli2.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[1], 0.1), 2).trim()));
      } else if (theOscMessage.addrPattern().equals("/A3_V")) {
        OSCSig = true;
        sli3.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[2], 0.1), 2).trim()));
      } else if (theOscMessage.addrPattern().equals("/A4_V")) {
        OSCSig = true;
        sli4.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[3], 0.1), 2).trim()));
      } else if (theOscMessage.addrPattern().equals("/A5_V")) {
        OSCSig = true;
        sli5.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[4], 0.1), 2).trim()));
      } else if (theOscMessage.addrPattern().equals("/A6_V")) {
        OSCSig = true;
        sli6.setValue(float(nfc(lerp( theOscMessage.get(0).floatValue(), OSCIOthread[5], 0.1), 2).trim()));
      }
      // println("OSC Message\n A1 : "+ nfc(cueArmAngle[0], 2)+", A2 : "+ nfc(cueArmAngle[1], 2)+", A3 : "+ nfc(cueArmAngle[2], 2)+", A4 : "+ nfc(cueArmAngle[3], 2)+", A5 : "+ nfc(cueArmAngle[4], 2)+", A6 : "+ nfc(cueArmAngle[5], 2));

      if (frameCount%60 ==0) {
        OSCSig = true;
        for (int x = 0; x<6; x++) {
          if (theOscMessage.addrPattern().equals("/A"+x+1+"_V")) {
            OSCIOthread[x] = theOscMessage.get(0).floatValue();
          }
        }
      }
    } else {
    }
  }
}


//-------------------------------------------------------------------------------------------------按鈕-------------------------------------------------------------------------------------------------

void Send(int theValue) {                                                                         //debug送出
  //debugTextfield.submit();
  hiwinClient.write(cp5.get(Textfield.class, "DebugInput").getText());
  println("Sending Data to Hiwin : "+cp5.get(Textfield.class, "DebugInput").getText());
  debugTextfield.clear();
}

void Play(int theValue) {                                                                         //播放script
  if (to1data == 2) {
    scripIsplaying = true;
  }
}

void Stop(int theValue) {                                                                         //停止script

  FilmSlide.setValue(0);
  playTime =0;
  countTime =0;
  armRunTimeSubtraction=0;
  to1data =0;
  FilmSlide.unlock();
  speedSlider.unlock();
  Scro1.unlock();
  if ( scripIsplaying == true) {
    println("End the Show");
  }
  scripIsplaying = false;
  playModeSelect =0;
  scripIsplaying = false;
  orderCount =1;
  backHome =true;
}
//-------------------------------------------------------------------------------------------------Jog調整按鈕-------------------------------------------------------------------------------------------------

void a1P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[0] +=0.5;
    sli1.setValue(ArmAngle[0]);
  }
}
void a1M(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[0] -=0.5;
    sli1.setValue(ArmAngle[0]);
  }
}

void a2P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[1] +=0.5;
    sli2.setValue(ArmAngle[1]);
  }
}

void a2M(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[1] -=0.5;
    sli2.setValue(ArmAngle[1]);
  }
}

void a3P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[2] +=0.5;
    sli3.setValue(ArmAngle[2]);
  }
}

void a3M(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[2] -=0.5;
    sli3.setValue(ArmAngle[2]);
  }
}

void a4P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[3] +=0.5;
    sli4.setValue(ArmAngle[3]);
  }
}

void a4M(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[3] -=0.5;
    sli4.setValue(ArmAngle[3]);
  }
}

void a5P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[4] +=0.5;
    sli5.setValue(ArmAngle[4]);
  }
}

void a5M (int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[4] -=0.5;
    sli5.setValue(ArmAngle[4]);
  }
}

void a6P(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[5] +=0.5;
    sli6.setValue(ArmAngle[5]);
  }
}

void a6M(int theValue) {
  if (modeSelect ==1 || modeSelect ==5 ) {
    ArmAngle[5] -=0.5;
    sli6.setValue(ArmAngle[5]);
  }
}


void realTimeB(int theValue) {                                                                         //Realtime按鈕
  if (hiwinClient.active()) {
    if ( realtime == false && backHome != true) {
      realtime =true;
      if (modeSelect == 3) {
        Scro1.lock();
      }
    } else if (realtime == true && backHome != true) {
      realtime =false;
      if (modeSelect ==3) {
        playTime =0;
        countTime =0;
        armRunTimeSubtraction=0;
        to1data =0;
        FilmSlide.unlock();
        speedSlider.unlock();
        Scro1.unlock();
        if ( scripIsplaying == true) {
          println("End the Show");
        }
        playModeSelect =0;
        scripIsplaying = false;
        orderCount =1;
        backHome =true;
      }
    }
  }
}
void backHomeB(int theValue) {                                                                         //回Home按鈕
  backHome = true;
}

void  HCC(boolean theValue) {                                                                         //TCP連線按鈕
  if ( theValue == true) {
    if (cp5.get(Textfield.class, "IPInput").getText().toString().length() >= 11|| cp5.get(Textfield.class, "PORTInput").getText().toString().length() >= 4) {
      println("Connectting to "+cp5.get(Textfield.class, "IPInput").getText().toString()+" : "+cp5.get(Textfield.class, "PORTInput").getText().toString());
      try {
        Socket socket = new Socket();
        // 設定 timeout 為 2 秒（2000 毫秒）
        socket.connect(new InetSocketAddress(cp5.get(Textfield.class, "IPInput").getText().toString(), int(cp5.get(Textfield.class, "PORTInput").getText().toString().trim())), 1000);
        ipTextfield.lock();
        portTextfield.lock();
        hiwinClient = new Client(this, socket);
        //exec("/usr/bin/say", "上銀手臂連線成功");
        println("Connection successful!");
      }
      catch (IOException e) {
        HiwinConnectionCheck.setOff();
        println("Connection failed：" + e.getMessage());
        //exec("/usr/bin/say", "上銀手臂連線失敗");
      }
    } else {
      ipTextfield.unlock();
      portTextfield.unlock();
      println("No ip or port input");
      //exec("/usr/bin/say", "請輸入_I_P_位置與Port");
      HiwinConnectionCheck.setOff();
    }
    //if (hiwinClient.active() == false) {

    //  hiwinClient.stop();
    //  realtime =false;
    //  rTB.setValue(0);
    //  HiwinConnectionCheck.setOff();
    //}
  } else {

    hiwinClient.stop();
    realtime =false;
    rTB.setValue(0);
  }
}
void  SVC(boolean theValue) {                                                                         //Servo按鈕
  if (theValue == true) {
    servoONOFF = true;
    sendingSERVO (ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
    println("Servo ON");
  } else {
    servoONOFF = false;
    sendingSERVO (ArmAngle[0], ArmAngle[1], ArmAngle[2], ArmAngle[3], ArmAngle[4], ArmAngle[5]);
    println("Servo OFF");
  }
}

void  OSCIO(boolean theValue) {

  if (theValue == true) {
    OSCIOisON =true;
  } else {
    OSCIOisON =false;
  }
}

void  SetCue(boolean theValue) {   //Cue模式SetCue按鈕
  if (listBoxisSelect ==true) {
    if ( cp5.get(Textfield.class, "SecondDuation").getText().equals("")) {
      println("No Duation Time");
    } else if (float(cp5.get(Textfield.class, "SecondDuation").getText().toString().trim())>0) {
      String nowDATA = "Cue "+str(mouseSelectItem+2)+" : A1_"+nfc(cueArmAngle[0], 2)+", A2_"+nfc(cueArmAngle[1], 2)+", A3_"+nfc(cueArmAngle[2], 2)+", A4_"+nfc(cueArmAngle[3], 2)+", A5_"+nfc(cueArmAngle[4], 2)+", A6_"+nfc(cueArmAngle[5], 2)+", S_"+cp5.get(Textfield.class, "SecondDuation").getText();
      cueList.addItem("Cue "+str(mouseSelectItem+2)+" : A1_"+nfc(cueArmAngle[0], 2)+", A2_"+nfc(cueArmAngle[1], 2)+", A3_"+nfc(cueArmAngle[2], 2)+", A4_"+nfc(cueArmAngle[3], 2)+", A5_"+nfc(cueArmAngle[4], 2)+", A6_"+nfc(cueArmAngle[5], 2)+", S_"+cp5.get(Textfield.class, "SecondDuation").getText(), mouseSelectItem);
      CColor c = new CColor();
      c.setBackground(color(0, 45, 90, 80));
      cp5.get(ListBox.class, "cueDD").getItem(mouseSelectItem).put("color", c);
      for (int x = CueCOUNT-2; x>=mouseSelectItem; x--) {
        CueNum = cueList.getItem(x).get("text").toString().substring((cueList.getItem(x).get("text").toString().indexOf("CUE "))+4, (cueList.getItem(x).get("text").toString().indexOf(" : A1_")));
        CueInfo = cueList.getItem(x).get("text").toString().substring((cueList.getItem(x).get("text").toString().indexOf(" : A1_")));
        CueValueNum = cueList.getItem(x).get("value").toString();
        CCueNum =Integer.parseInt(CueNum.trim())+1;
        CCueValueNum = Integer.parseInt(CueValueNum.trim())+1;
        String afterdelete = "CUE "+str(CCueNum)+CueInfo;
        cueList.getItem(x+1).put("name", afterdelete);
        cueList.getItem(x+1).put("text", afterdelete);
        cueList.getItem(x+1).put("value", str(CCueValueNum));
      }
      cueList.getItem(mouseSelectItem+1).put("name", nowDATA);
      cueList.getItem(mouseSelectItem+1).put("text", nowDATA);
      CueCOUNT++;
      insertCheck = true;
      cp5.get(Textfield.class, "SecondDuation").clear();
    }
  } else {
    if (cp5.get(Textfield.class, "SecondDuation").getText().equals("")&& CueCOUNT >1) {
      println("No Duation Time");
    } else if (cp5.get(Textfield.class, "SecondDuation").getText().equals("") && CueCOUNT == 1) {
      cueList.addItem("Cue "+str(CueCOUNT)+" : A1_"+nfc(cueArmAngle[0], 2)+", A2_"+nfc(cueArmAngle[1], 2)+", A3_"+nfc(cueArmAngle[2], 2)+", A4_"+nfc(cueArmAngle[3], 2)+", A5_"+nfc(cueArmAngle[4], 2)+", A6_"+nfc(cueArmAngle[5], 2)+", S_"+0, CueCOUNT);
      CueCOUNT++;
      cp5.get(Textfield.class, "SecondDuation").clear();
      CColor c = new CColor();
      c.setBackground(color(0, 45, 90, 80));
      cp5.get(ListBox.class, "cueDD").getItem(CueCOUNT).put("color", c);
    } else if (float(cp5.get(Textfield.class, "SecondDuation").getText().toString().trim())>0) {
      cueList.addItem("Cue "+str(CueCOUNT)+" : A1_"+nfc(cueArmAngle[0], 2)+", A2_"+nfc(cueArmAngle[1], 2)+", A3_"+nfc(cueArmAngle[2], 2)+", A4_"+nfc(cueArmAngle[3], 2)+", A5_"+nfc(cueArmAngle[4], 2)+", A6_"+nfc(cueArmAngle[5], 2)+", S_"+cp5.get(Textfield.class, "SecondDuation").getText(), CueCOUNT);
      CueCOUNT++;
      cp5.get(Textfield.class, "SecondDuation").clear();
      CColor c = new CColor();
      c.setBackground(color(0, 45, 90, 80));
      cp5.get(ListBox.class, "cueDD").getItem(CueCOUNT).put("color", c);
    }
  }
}
void  DeleteCue(boolean theValue) {                                                                         //Cue模式刪除Cue按鈕
  CueCOUNT=CueCOUNT-1;
  println("Delete : "+cueList.getItem(mouseSelectItem).get("name"));
  cueList.removeItem(cueList.getItem(mouseSelectItem).get("name").toString());

  for (int x = mouseSelectItem; x<=CueCOUNT+1; x++) {
    CueNum = cueList.getItem(x).get("text").toString().substring((cueList.getItem(x).get("text").toString().indexOf("CUE "))+4, (cueList.getItem(x).get("text").toString().indexOf(" : A1_")));
    CueInfo = cueList.getItem(x).get("text").toString().substring((cueList.getItem(x).get("text").toString().indexOf(" : A1_")));
    CueValueNum = cueList.getItem(x).get("value").toString();
    CCueNum =Integer.parseInt(CueNum.trim())-1;
    CCueValueNum = Integer.parseInt(CueValueNum.trim())-1;
    String afterdelete = "CUE "+str(CCueNum)+CueInfo;
    cueList.getItem(x).put("name", afterdelete);
    cueList.getItem(x).put("text", afterdelete);
    cueList.getItem(x).put("value", str(CCueValueNum));
  }
}
void  ModifyCue(boolean theValue) {                                                                         //Cue模式修改Cue按鈕
  secondDua.keepFocus(false);
  if (mouseSelectItem>=0) {
    if (messageBox.isVisible()) {
      messageBox.hide();
    } else {
      messageBox.show();
    }
  }
}

void  SaveScript(boolean theValue) {                                                                         //Cue模式儲存Json按鈕
  saveFileS = 1;
}


void  LoadScript(boolean theValue) {                                                                         //Cue模式讀取Json按鈕
  selectInput("Select a file to process:", "fileSelectedload");
}
void  PreviewScript(boolean theValue) {                                                                         //Cue模式PreviewJson按鈕
  if (CueCOUNT > 2) {
    if (JsonPreview ==false) {
      cPreview.setLabel("Stop Preview");
      JsonPreview =true;
    } else if (JsonPreview ==true) {
      JsonPlayStep=0;
      JsonPlayStart=0;
      JsonCountTime=0;
      JsonPreview =false;
      JsonCueisPlaying=0;
      cPreview.setLabel("Preview Script");
      CColor c = new CColor();
      for (int x = 0; x<CueCOUNT; x++) {
        c.setBackground(color(0, 45, 90, 100));
        cp5.get(ListBox.class, "cueDD").getItem(x).put("color", c);
      }
    }
  } else {
  }
}

void  NewScript(boolean theValue) {
  CueCOUNT = 1;
  listBoxisSelect = false;
  cueList.clear();
}

//-------------------------------------------------------------------------------------------------Cue模式Slider-------------------------------------------------------------------------------------------------

void axis_1(float theValue) {
  if (modeSelect == 5) {
    a1f.setValue(nfc(theValue, 2));
  }
}
void axis_2(float theValue) {
  if (modeSelect == 5) {
    a2f.setValue(nfc(theValue, 2));
  }
}
void axis_3(float theValue) {
  if (modeSelect == 5) {
    a3f.setValue(nfc(theValue, 2));
  }
}
void axis_4(float theValue) {
  if (modeSelect == 5) {
    a4f.setValue(nfc(theValue, 2));
  }
}
void axis_5(float theValue) {
  if (modeSelect == 5) {
    a5f.setValue(nfc(theValue, 2));
  }
}
void axis_6(float theValue) {
  if (modeSelect == 5) {
    a6f.setValue(nfc(theValue, 2));
  }
}

void Fslider(int theValue) {
}

void playSpeed(int theValue) {
  playSpeedpercent =theValue;
}

//-------------------------------------------------------------------------------------------------Json下拉選單-------------------------------------------------------------------------------------------------

void Json_Selector(int n) {
  jsonFile = sketchPath("")+"data/json/"+FileP[n];
  realtime = false;
  FilmSlide.setValue(0);
  runTime ="00 : 00";
  if (jsonFile.indexOf(".json") > 0) {
    json = loadJSONObject(jsonFile);
    Armjson = json.getJSONArray("jointsData");  //Armjson.size()資料數量
    armJsonDataValue = Armjson.size();
    JSONObject armOrder = Armjson.getJSONObject(0);  //順序更改
    int armRunTime = armOrder.getInt("time");
    JSONObject axisInfo = armOrder.getJSONObject("angles");
    FilmSlide.setRange(0, armJsonDataValue-1);
    for (int x = 0; x<6; x++) {
      jsonJoint[x] =axisInfo.getFloat("J"+(x+1));
      jsonInitAngle[x] = jsonJoint[x];
    }
    println(FileP[n]+" - already loaded");
    to1data = 1;
    println("1st. JSON data\n A1 : "+jsonInitAngle[0]+", A2 : "+jsonInitAngle[1]+", A3 : "+jsonInitAngle[2]+", A4 : "+jsonInitAngle[3]+", A5 : "+jsonInitAngle[4]+", A6 : "+jsonInitAngle[5]);
  } else {
    println(FileP[n]+" - this is not josn file");
  }
}
//-------------------------------------------------------------------------------------------------ＭodeSelect模式選擇-------------------------------------------------------------------------------------------------
void ModeBar(int a) {
  if ( a == 1) {
    modeSafty =0;
    modeSelect = 2;
    scripIsplaying = false;
    FilmSlide.setValue(0);
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    debugMode = false;
    backHome =true;
  } else if ( a == 2) {
    try {
      // cue new file
      f = new File(sketchPath("")+"data/json/");
      paths = f.list();
    }
    catch(Exception e) {
      // if any error occurs
      e.printStackTrace();
    }
    FileP = new String[paths.length];
    for (int x = 0; x< paths.length; x++) {
      FileP[x] = paths[x];
    }
    Scro1.clear();
    Scro1.addItems(FileP);
    modeSafty =0;
    modeSelect = 3;
    scripIsplaying = false;
    FilmSlide.setValue(0);
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    debugMode = false;
    backHome =true;
  } else if (a ==0) {
    modeSafty =0;
    modeSelect = 1;
    scripIsplaying = false;
    FilmSlide.setValue(0);
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    debugMode = false;
    backHome =true;
  } else if (a==4) {
    scripIsplaying = false;
    FilmSlide.setValue(0);
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    backHome =true;
    debugMode = true;
    modeSelect = 4;
  } else if (a==3) {
    scripIsplaying = false;
    FilmSlide.setValue(0);
    playTime =0;
    countTime =0;
    armRunTimeSubtraction=0;
    to1data =0;
    playModeSelect =0;
    scripIsplaying = false;
    orderCount =1;
    backHome =true;
    debugMode = false;
    modeSelect = 5;
  }
}
//-------------------------------------------------------------------------------------------------Cue表選擇-------------------------------------------------------------------------------------------------

void cueDD(int n) {
  mouseSelectItem = n;

  mCue = cueList.getItem(mouseSelectItem).get("text").toString().substring(0, (cueList.getItem(mouseSelectItem).get("text").toString().indexOf(": A1_")));
  mSA1 = cueList.getItem(mouseSelectItem).get("text").toString().substring((cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A1_"))+3, (cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", A2_")));
  mSA2 = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A2_")+3, cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", A3_"));
  mSA3 = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A3_")+3, cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", A4_"));
  mSA4 = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A4_")+3, cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", A5_"));
  mSA5 = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A5_")+3, cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", A6_"));
  mSA6 = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("A6_")+3, cueList.getItem(mouseSelectItem).get("text").toString().indexOf(", S_"));
  cueTime = cueList.getItem(mouseSelectItem).get("text").toString().substring(cueList.getItem(mouseSelectItem).get("text").toString().indexOf("S_")+2);

  sli1.setValue(float(mSA1));
  sli2.setValue(float(mSA2));
  sli3.setValue(float(mSA3));
  sli4.setValue(float(mSA4));
  sli5.setValue(float(mSA5));
  sli6.setValue(float(mSA6));

  cuel.setValue(mCue);
  sf.setValue(cueTime);
  a1f.setValue(mSA1);
  a2f.setValue(mSA2);
  a3f.setValue(mSA3);
  a4f.setValue(mSA4);
  a5f.setValue(mSA5);
  a6f.setValue(mSA6);
}

//-------------------------------------------------------------------------------------------------修改Cue表視窗-------------------------------------------------------------------------------------------------

void messageBox() {
  messageBox = cp5.addGroup("messageBox", width/2-200, 820, 400);
  messageBox.setBackgroundHeight(220);
  messageBox.setBackgroundColor(color(0, 100));
  messageBox.hideBar();


  Textlabel l = cp5.addTextlabel("messageBoxLabel", "Modify Cue Point", 400/2-60, 15).setFont(createFont("", 5));
  l.moveTo(messageBox).getCaptionLabel().align(ControlP5.CENTER, ControlP5.CENTER);

  cuel = cp5.addTextlabel("cueLabel").setPosition(20, 60).setSize(20, 60).setFont(createFont("", 5));
  cuel.moveTo(messageBox).getCaptionLabel().align(ControlP5.CENTER, ControlP5.CENTER);

  Textlabel arml = cp5.addTextlabel("armLabel").setPosition(80, 40).setSize(20, 60).setFont(createFont("", 5));
  arml.moveTo(messageBox).getCaptionLabel().align(ControlP5.CENTER, ControlP5.CENTER);
  arml.setValue("A1         A2         A3         A4         A5         A6         Sec.");

  Textlabel noiticel = cp5.addTextlabel("noiticeLabel").setPosition(400/2-90, 80).setSize(20, 60).setFont(createFont("", 5));
  noiticel.moveTo(messageBox).getCaptionLabel().align(ControlP5.CENTER, ControlP5.CENTER);
  noiticel.setValue("Please move the slider and keyin duation");

  sf = cp5.addTextfield("sec_input", 315, 57, 35, 20).setColorBackground(color(37, 83, 89));                              //秒數修改
  sf.getCaptionLabel().setVisible(false);
  sf.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);

  a1f = cp5.addTextfield("a1_input", 75, 57, 35, 20) ;                           //a1修改
  a1f.getCaptionLabel().setVisible(false);
  a1f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a1f.lock();

  a2f = cp5.addTextfield("a2_input", 115, 57, 35, 20) ;                           //a2修改
  a2f.getCaptionLabel().setVisible(false);
  a2f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a2f.lock();

  a3f = cp5.addTextfield("a3_input", 155, 57, 35, 20) ;                           //a3修改
  a3f.getCaptionLabel().setVisible(false);
  a3f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a3f.lock();

  a4f = cp5.addTextfield("a4_input", 195, 57, 35, 20) ;                           //a4修改
  a4f.getCaptionLabel().setVisible(false);
  a4f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a4f.lock();

  a5f = cp5.addTextfield("a5_input", 235, 57, 35, 20) ;                           //a5修改
  a5f.getCaptionLabel().setVisible(false);
  a5f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a5f.lock();

  a6f = cp5.addTextfield("a6_input", 275, 57, 35, 20) ;                           //a6修改
  a6f.getCaptionLabel().setVisible(false);
  a6f.moveTo(messageBox).setColorActive(color(100)).setInputFilter(ControlP5.FLOAT);
  a6f.lock();

  Button b1 = cp5.addButton("MbuttonOK");                                //ＯＫ按鈕
  b1.setPosition( (400/2)-120, 100)
    .setSize(80, 24)
    .moveTo(messageBox)
    .setColorBackground(color(40))
    .setColorActive(color(20))
    ;

  b1.setBroadcast(false)
    .setValue(1)
    .setBroadcast(true)
    .setCaptionLabel("OK")
    ;

  Button b2 = cp5.addButton("MbuttonCancel")                                //取消按鈕
    .setPosition( (400/2)+40, 100)
    .setSize(80, 24)
    .moveTo(messageBox)
    .setBroadcast(false)
    .setValue(0)
    .setBroadcast(true)
    .setCaptionLabel("Cancel")
    .setColorBackground(color(40))
    .setColorActive(color(20));
}

// function buttonOK will be triggered when pressing
// the OK button of the messageBox.
void MbuttonOK(int theValue) {
  println("Already modify this cue");
  messageBoxString = mCue+" : A1_"+nfc(cueArmAngle[0], 2)+", A2_"+nfc(cueArmAngle[1], 2)+", A3_"+nfc(cueArmAngle[2], 2)+", A4_"+nfc(cueArmAngle[3], 2)+", A5_"+nfc(cueArmAngle[4], 2)+", A6_"+nfc(cueArmAngle[5], 2)+", S_"+nfc(float(((Textfield)cp5.getController("sec_input")).getText().trim()), 2);
  cueList.getItem(mouseSelectItem).put("name", messageBoxString);
  cueList.getItem(mouseSelectItem).put("text", messageBoxString);
  secondDua.keepFocus(true);
  messageBox.hide();
}

// function buttonCancel will be triggered when pressing
// the Cancel button of the messageBox.
void MbuttonCancel(int theValue) {
  println("Cancel");
  secondDua.keepFocus(true);
  messageBox.hide();
}

void controlEvent(ControlEvent theEvent) {
}
//-------------------------------------------------------------------------------------------------檔案讀取作動-------------------------------------------------------------------------------------------------

void fileSelectedload(File selection) {
  if (selection == null) {
    println("cancel load");
  } else {
    if (selection.getAbsolutePath().indexOf(".json") > 0) {
      loadJsonFilePath = selection.getAbsolutePath();
      println("Json File selected : " + selection.getAbsolutePath());
      loadFileS =true;
    } else {
      println("This is not a Json File");
      loadFileS =false;
    }
  }
}

//-------------------------------------------------------------------------------------------------檔案存作動-------------------------------------------------------------------------------------------------
void fileSelectedsave(File selection) {
  if (selection == null) {
    println("cancel save");
  } else {
    saveJSONObject( LOADSAVEjson, selection.getAbsolutePath()+".json");
    saveFileS = 0;
  }
}
//-------------------------------------------------------------------------------------------------!!伺服器資訊!!-------------------------------------------------------------------------------------------------

void disconnectEvent(Client someClient) {
  dissconnectDataIn = hiwinClient.read();
  if (dissconnectDataIn == -1 && disConnect == false) {
    HiwinConnectionCheck.setOff();
    //exec("/usr/bin/say", "上銀手臂以斷線");
    disConnect = true;
    dissconnectDataIn = 0;
  }
}
//-------------------------------------------------------------------------------------------------!!資料傳送!!-------------------------------------------------------------------------------------------------

void sendingData( float axis1, float axis2, float axis3, float axis4, float axis5, float axis6) {
  if (hiwinIsonline ==true && frameCount % 15 == 0) {
    hiwinClient.write("<"+str(101)+", "+str(1000/frameRate)+", "+nfc(axis1, 4)+", "+nfc(axis2, 4)+", "+nfc(axis3, 4)+", "+nfc(axis4, 4)+", "+nfc(axis5, 4)+", "+nfc(axis6, 4)+">");
    println(frameCount);
  }
}

void sendingSERVO( float axis1, float axis2, float axis3, float axis4, float axis5, float axis6) {
  if (hiwinIsonline ==true) {
    if (servoONOFF == true) {
      hiwinClient.write("<"+str(102)+", "+str(1000/frameRate)+", "+nfc(axis1, 4)+", "+nfc(axis2, 4)+", "+nfc(axis3, 4)+", "+nfc(axis4, 4)+", "+nfc(axis5, 4)+", "+nfc(axis6, 4)+">");
    } else if (servoONOFF == false) {
      hiwinClient.write("<"+str(103)+", "+str(1000/frameRate)+", "+nfc(axis1, 4)+", "+nfc(axis2, 4)+", "+nfc(axis3, 4)+", "+nfc(axis4, 4)+", "+nfc(axis5, 4)+", "+nfc(axis6, 4)+">");
    }
  }
}
