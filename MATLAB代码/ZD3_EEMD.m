%% 清空环境
clear all
clc

%% EEMD分解
% t = 1:1:820;
%t = 1:1:117;
%t = 1:1:82;
%t = 1:1:28;
 
% data = xlsread('H:\大论文图片\大论文文件\白家包采样数据\日采样频率.xlsx','B2:B821') %导入周期项预测数据820组 
% data = xlsread('H:\大论文图片\大论文文件\白家包采样数据\周采样频率.xlsx','B2:B821') %导入周期项预测数据117组 
% data = xlsread('H:\大论文图片\大论文文件\白家包采样数据\旬采样频率.xlsx','B2:B83') %导入周期项预测数据82组
% data = xlsread('H:\大论文图片\大论文文件\白家包采样数据\月采样频率.xlsx','B2:B28') %导入周期项预测数据82组
 
%% 绘图
% figure()
% plot(data,'b','linewidth',2.0)

% xlabel('Monitoring period(day)','fontsize',14,'FontName','Times New Roman');
%xlabel('Monitoring period(week)','fontsize',14,'FontName','Times New Roman');
%xlabel('Monitoring period(ten-day)','fontsize',14,'FontName','Times New Roman');
%xlabel('Monitoring period(month)','fontsize',14,'FontName','Times New Roman');

% ylabel('Accumulated displacement(mm)','fontsize',14,'FontName','Times New Roman');

% string = {'日累计位移'};
%string = {'周累计位移'};
%string = {'旬累计位移'};
%string = {'月累计位移'};

% title(string,'fontsize',18,'FontName','宋体')
%  imf = pEEMD(data,t,0.2,200);
