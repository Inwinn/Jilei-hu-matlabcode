%% 清空环境
clear all
clc

%% 导入数据
% 1、导入三个时间尺度下的预测数据（训练集与测试集的占比相同）
% data = xlsread('H:\小论文\1英文小论文\预测模型\GRU\日数据.xlsx','D2:M821') %导入周期项预测数据820组 
data = xlsread('H:\小论文\1英文小论文\预测模型\GRU\周数据1.xlsx','D2:M118') %导入周期项预测数据117组 
% data = xlsread('H:\小论文\1英文小论文\预测模型\GRU\旬数据1.xlsx','D2:M83')  %导入周期项预测数据82组 

% 2、导入三个时间尺度下的数据，测试集的占比相同
%data = xlsread('C:\Users\Administrator\Desktop\小论文\预测模型\GRU\日数据.xlsx','R2:AA650') %导入周期项预测数据649组，测试集与旬数据相同 
%data =xlsread('C:\Users\Administrator\Desktop\小论文\预测模型\GRU\周数据.xlsx','R2:AA110') %导入周期项预测数据109组，测试集与旬数据相同
%data = xlsread('C:\Users\Administrator\Desktop\小论文\预测模型\GRU\旬数据.xlsx','D2:M83') %导入周期项预测数据82组

% 3、确定输入数据和输出数据
input = data(:,2:10)'; %将2至8列数据，即7项诱发因素作为模型输入数据，用于预测周期项位移；将导入的数据进行转置
output = data(:,1)';  %将周期项位移作为模型的输出项；将导入的数据进行转置
nwhole = size(input,2);%提取出导入数据的行数，确定后续训练集和测试集的分配总行数

%% 划分训练集和测试集
temp = randperm(nwhole);

% 1、确定训练集和测试集各自占比
train_ratio = 0.768  %训练集取80%测试集取20%
%train_ratio = 0.971  %日数据中测试集与旬的测试集相同
%train_ratio = 0.826  %周数据中测试集与旬的测试集相同

% 2、确定训练集和测试集需要导入的数据量
ntrain = round(nwhole*train_ratio);  %用行数乘以占比得到训练集需要提取出的行数
ntest = nwhole-ntrain;  %利用总的行数减去训练集的行数，得到测试集的行数

% 3、导入训练集的输入项和输出项
input_train = input(:,1:ntrain);  %根据上面所得到的的行数，提取出导入数据中的训练集得输入项
output_train = output(:,1:ntrain);  %根据所上面所得到的行数，提取出导入数据中的训练集的输出项

% 4、导入测试集的输入项和输出项
input_test = input(:, ntrain+1:ntrain+ntest);  %得到数据中的测试集的输入项
output_test = output(:,ntrain+1:ntrain+ntest);  %得到数据中测试集的输出项

%% 数据的初步处理
% 1、训练集数据的归一化处理
[inputn_train,inputps] = mapminmax(input_train);  %将训练集的输入项进行归一化处理
[outputn_train,outputps] = mapminmax(output_train);  %将训练集的输出项进行归一化处理

% 2、测试集数据的归一化处理
inputn_test = mapminmax('apply',input_test,inputps);   %将测试集的输入项进行归一化处理
outputn_test = mapminmax('apply',output_test,outputps);   %将测试集的输出项进行归一化处理

% 3、确定训练集和测试集的数据量（方便后面对模型结果的评价）
N1 = size(output_train,2);
N = size(output_test,2); %提取出测试集输入样本的列数（这个使用来算后面的相关系数的，但为什么可以这么算，还不知道）

%% GRU模型基本参数的确定
% 1、输入数据的维度
inputSize  = size(inputn_train,1);  
 
% 2、输出数据的维度
outputSize = size(outputn_train,1);   

% 3、设置隐藏单元数
numhidden_units = 20;  

% 4、设置随机种子
rng('default')   %（这个随机种子是拿来干啥的我也不知道）

%% GRU模型的搭建
%GRU层参数设置
%输入层设置 sequenceInputLayer
%学习层设置 gruLayer
%全连接层设置 fullyConnectedLayer
%epoch后学习率更新

layers = [ ...
    sequenceInputLayer(inputSize,'name','input')  %输入层设置为输入数据的维度                
    gruLayer(numhidden_units,'Outputmode','sequence','name','hidden1')   %学习层设置为隐藏单元的数量
    dropoutLayer(0.2,'name','dropout')   %这个还不知道是啥，为啥要取0.2
    fullyConnectedLayer(outputSize,'name','fullconnect')  %全连接层取为输出数据（dense层）            
    regressionLayer('name','out')];  %这个也不知道用来干啥的

%指定训练选项，求解器设置为adam， 1000 轮训练。
%1梯度阈值设置为 1。指定初始学习率 0.005，在 100 轮训练后通过乘以因子 0.2 来降低学习率。
%2梯度阈值设置为 1。指定初始学习率 0.005，在 100 轮训练后通过乘以因子 0.2 来降低学习率。
opts = trainingOptions('adam', ...
    'MaxEpochs',500, ...   %选择最大迭代次数为 1000次
    'miniBatchSize',10, ...
    'GradientThreshold',1,...
    'ExecutionEnvironment','cpu',... %执行环境为单 CPU 环境
    'InitialLearnRate',0.01, ...  %初始学习率为0.005
    'LearnRateSchedule','piecewise', ...
    'LearnRateDropPeriod',100, ...  %在学习100次后，将学习效率降为0,2（应该是为了迭代收敛更快）
    'ValidationFrequency',1, ...  %迭代频率10次迭代
    'LearnRateDropFactor',1, ...
    'Verbose',0, ...
    'Plots','training-progress');
tic  

%% GRU模型的训练
% 1、模型的训练
GRUnet = trainNetwork(inputn_train ,outputn_train ,layers,opts);
GRUnet = resetState(GRUnet)
toc;
[GRUnet,GRUoutputr_train]= predictAndUpdateState(GRUnet,inputn_train);

% 2、模型的预测
[GRUnet,GRUoutputr_test] = predictAndUpdateState(GRUnet,inputn_test);  %网络测试输出

%% 输出数据的反归一化
% 1、训练集的反归一化
GRUoutput_train = mapminmax('reverse',GRUoutputr_train,outputps); %训练集预测数据的反归一化

%2、测试集的反归一化
GRUoutput_test = mapminmax('reverse',GRUoutputr_test,outputps);  %测试集预测数据的反归一化

%% 模型评价
% 1、计算训练集误差
error_train = GRUoutput_train'-output_train';  %计算测试集预测值的实际误差
pererror_train = error_train./output_train';
error2 = error_train';
pererror2 = pererror_train';

avererror2 = sum(abs(error2))/(ntrain);  %计算测试集预测值的平均误差
averpererror2 = sum(abs(pererror2))/(ntrain);

% 2、计算测试集各项误差
error_test = GRUoutput_test'-output_test';  %计算测试集预测值的实际误差
pererror_test = error_test./output_test';
error = error_test';
pererror = pererror_test';

avererror = sum(abs(error))/(ntest);  %计算测试集预测值的平均误差
averpererror = sum(abs(pererror))/(ntest);

% 3、计算训练集评价指标
   %相关系数
R2 = (((N1 * sum(GRUoutput_train .* output_train) - sum(GRUoutput_train) * sum(output_train)))^2)/((N1 * sum((GRUoutput_train).^2) - (sum(GRUoutput_train))^2) * (N1 * sum((output_train).^2) - (sum(output_train))^2));  
   %均方根误差RMSE
RMSE2 = sqrt(mean((error2).^2)); %计算测试集预测值的均方根误差
   %平均绝对误差
MAE1 = (sum(abs(output_train-GRUoutput_train)))./N1

% 4、计算测试集评价指标
   %相关系数
 R = (((N * sum(GRUoutput_test .* output_test) - sum(GRUoutput_test) * sum(output_test)))^2)/((N * sum((GRUoutput_test).^2) - (sum(GRUoutput_test))^2) * (N * sum((output_test).^2) - (sum(output_test))^2)); 
   %均方根误差
   RMSE = sqrt(mean((error).^2)); %计算测试集预测值的均方根误差
   %平均绝对误差
   MAE = (sum(abs(output_test-GRUoutput_test)))./N
   
 % 5、屏幕输出函数
disp('GRU网络预测绝对平均误差MAE');
disp(avererror);
disp('GRU网络预测平均绝对误差百分比MAPE');
disp(averpererror)
disp('GRU网络预测均方根误差RMSE')
disp(MAE)
disp(RMSE)
disp(R)

%% 绘图
% 1、绘制训练集图
figure()
plot(GRUoutput_train,'b--','linewidth',2.0) 
hold on
plot(output_train,'r:.','linewidth',2.0)       

%legend( '5因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);
%legend( '7因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);
legend( '9因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);

%xlabel('监测周期/日','fontsize',12,'FontName','宋体');
%xlabel('监测周期/周','fontsize',12,'FontName','宋体');
xlabel('监测周期/旬','fontsize',12,'FontName','宋体');

ylabel('位移/mm','fontsize',12,'FontName','宋体');
string = {'GRU周期项预测结果';['R^2=' num2str(R2)];['RMSE=' num2str(RMSE2)];['MAE=' num2str(MAE1)]};
title(string)

% 2、绘制测试集图
figure()
plot(GRUoutput_test,'b--','linewidth',2.0)    
hold on
plot(output_test,'r:.','linewidth',2.0) 

%legend( '5因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);
%legend( '7因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);
legend( '9因素预测值','周期项实际值','Location','NorthEast','FontName','宋体','fontsize',11);

%xlabel('监测周期/日','fontsize',12,'FontName','宋体');
%xlabel('监测周期/周','fontsize',12,'FontName','宋体');
xlabel('监测周期/旬','fontsize',12,'FontName','宋体');

ylabel('位移/mm','fontsize',12,'FontName','宋体');
string = {'GRU周期项预测结果';['R^2=' num2str(R)];['RMSE=' num2str(RMSE)];['MAE=' num2str(MAE)]};
title(string)

% 3、误差图
figure()
stairs(pererror_test,'-.','Color',[255 50 0]./255,'linewidth',1.0)        
legend('模型预测相对误差','Location','NorthWest','FontName','宋体')
title('模型预测相对误差','fontsize',14,'FontName','宋体')
ylabel('误差值','fontsize',14,'FontName','宋体')
xlabel('样本数','fontsize',14,'FontName','宋体')
%------------------------------------------------------------------------------------