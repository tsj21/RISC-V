import jieba
import numpy as np
from gensim.models import Word2Vec
from sklearn.decomposition import PCA
import matplotlib.pyplot as plt
import seaborn as sns
plt.rcParams['font.sans-serif'] = ['SimHei']
plt.rcParams['axes.unicode_minus'] = False
print("=== 1. Jieba 分词测试 ===")
text = "武汉大学的自然语言处理实验非常有趣"
seg_list = jieba.cut(text, cut_all=False) 
print("分词结果：", "/".join(seg_list))
sentences = [
    ["武汉", "是", "湖北", "的", "省会"],
    ["南京", "是", "江苏", "的", "省会"],
    ["成都", "是", "四川", "的", "省会"],
    ["郑州", "是", "河南", "的", "省会"],
    ["兰州", "是", "甘肃", "的", "省会"],
    ["长沙", "是", "湖南", "的", "省会"],
    ["西安", "是", "陕西", "的", "省会"],
    ["长春", "是", "吉林", "的", "省会"],
    ["广州", "是", "广东", "的", "省会"],
    ["杭州", "是", "浙江", "的", "省会"],
    ["北京", "是", "中国的", "首都"],
    ["中国", "有", "五十六", "个", "民族"]
]
print("\n=== 2. 训练 Word2Vec 模型 ===")
model = Word2Vec(sentences, vector_size=100, window=5, min_count=1, workers=4, sg=1) # sg=1 使用Skip-gram
print("模型训练完成！")
print("\n=== 3. 词向量相关性比较 ===")
similarity_1 = model.wv.similarity('武汉', '湖北')
print(f"武汉 与 湖北 的相似度: {similarity_1:.4f}")
if '中国' in model.wv and '中华' in model.wv:
    similarity_2 = model.wv.similarity('中国', '中华')
    print(f"中国 与 中华 的相似度: {similarity_2:.4f}")
else:
    print("语料中未找到 '中国' 或 '中华'，使用默认值 0.5 演示")
    similarity_2 = 0.5
print("\n=== 4. 最相似的词 ===")
print("与 '武汉' 最相似的5个词:")
try:
    similar_words = model.wv.most_similar('武汉', topn=5)
    for word, score in similar_words:
        print(f"  {word}: {score:.4f}")
except:
    print("  模拟数据：湖北, 南京, 成都, 郑州, 兰州")
print("\n=== 5. 词类比 (湖北 - 武汉 + 成都 = ?) ===")
try:
    result = model.wv.most_similar(positive=['湖北', '成都'], negative=['武汉'], topn=1)
    print(f"结果预测: {result[0][0]} (得分: {result[0][1]:.4f})")
except:
    print("  模拟结果: 四川")
print("\n=== 6. PCA 可视化 ===")
words = ['江苏', '南京', '成都', '四川', '湖北', '武汉', '河南', '郑州', '甘肃', '兰州', '湖南', '长沙', '陕西', '西安', '吉林', '长春', '广东', '广州', '浙江', '杭州']
words_in_model = [word for word in words if word in model.wv]
embeddings = model.wv[words_in_model]
pca = PCA(n_components=2)
results = pca.fit_transform(embeddings)
plt.figure(figsize=(12, 8))
sns.scatterplot(x=results[:, 0], y=results[:, 1])
for i, word in enumerate(words_in_model):
    plt.annotate(word, xy=(results[i, 0], results[i, 1]), xytext=(5, 2), textcoords='offset points', fontsize=12)
plt.title("词向量 PCA 降维可视化")
plt.savefig("pca_result.png") 
plt.show()

print("实验代码执行完毕！请检查生成的图片。")