import express from "express";
import cors from "cors";
import crypto from "node:crypto";

const app=express();
app.use(cors({origin:(process.env.ALLOWED_ORIGINS||"https://lantern-roblox-connect.onrender.com").split(",").map(x=>x.trim())}));
app.use(express.json({limit:"5mb"}));
const LIMIT=50;
const usageStore=new Map();
const commandQueue=[];
const dayKST=()=>new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Seoul",year:"numeric",month:"2-digit",day:"2-digit"}).format(new Date());
const userOf=req=>String(req.header("x-lantern-user")||"").replace(/[^a-zA-Z0-9_-]/g,"").slice(0,80);
const auth=(req,res,next)=>{const expected=process.env.STUDIO_PLUGIN_TOKEN||"";const got=req.header("x-lantern-studio-token")||"";if(!expected||got.length!==expected.length||!crypto.timingSafeEqual(Buffer.from(got),Buffer.from(expected))){return res.status(401).json({error:"Studio plugin authentication failed"});}next();};
function currentUsage(user){const day=dayKST();const key=user+":"+day;let v=usageStore.get(key);if(!v){v={model:0,animation:0,map:0};usageStore.set(key,v);}return {day,limit:LIMIT,used:{...v},remaining:Object.fromEntries(Object.entries(v).map(([k,n])=>[k,Math.max(0,LIMIT-n)])),reset:"00:00 Asia/Seoul"};}
app.get("/health",(_req,res)=>res.json({ok:true,service:"LANTERN Roblox Connect API",mode:"built-in procedural generator",database:false,externalAIKeys:false,studio:!!process.env.STUDIO_PLUGIN_TOKEN}));
app.get("/api/status",(_req,res)=>res.json({ok:true,mode:"built-in",providers:{meshy:false,tripo:false,openai:false},database:false,studio:!!process.env.STUDIO_PLUGIN_TOKEN,features:["procedural-models","procedural-maps","local-drafts","studio-command-queue"]}));
app.get("/api/usage",(req,res)=>{const user=userOf(req);if(!user)return res.status(400).json({error:"x-lantern-user header required"});res.json(currentUsage(user));});
app.post("/api/jobs",(req,res)=>{const user=userOf(req);if(!user)return res.status(400).json({error:"x-lantern-user header required"});const {kind,prompt,payload}=req.body||{};if(!["model","animation","map"].includes(kind)||typeof prompt!=="string"||prompt.trim().length<2||prompt.length>5000)return res.status(400).json({error:"kind or prompt is invalid"});const usage=currentUsage(user);if(usage.used[kind]>=LIMIT)return res.status(429).json({error:"오늘 무료 생성 한도 50개를 모두 사용했습니다. 한국 시간 자정에 초기화됩니다."});usageStore.get(user+":"+usage.day)[kind]++;const id=crypto.randomUUID();const command={id,user,kind,prompt,payload:payload||{},createdAt:new Date().toISOString()};commandQueue.push(command);res.json({id,status:"completed",kind,mode:"built-in procedural",result:{queuedForStudio:true},usage:currentUsage(user)});});
app.get("/api/studio/next",auth,(req,res)=>{const user=userOf(req);const index=commandQueue.findIndex(x=>!x.claimed&&(user===""||x.user===user));if(index<0)return res.json({command:null});const command=commandQueue.splice(index,1)[0];res.json({command:{id:command.id,kind:command.kind,payload:command.payload,prompt:command.prompt}});});
app.post("/api/studio/ack",auth,(_req,res)=>res.json({ok:true}));
app.listen(process.env.PORT||10000,"0.0.0.0",()=>console.log("LANTERN API listening (built-in mode)"));
