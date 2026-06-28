import torch
import torch.nn as nn
class Config(object):
    def __init__(self, dataset, batch_size=32, max_len=32, embedding_dim=128, hidden_size=128, num_layers=2, dropout_rate=0.5, num_classes=10):
        self.batch_size = batch_size
        self.max_len = max_len
        self.embedding_dim = embedding_dim
        self.hidden_size = hidden_size
        self.num_layers = num_layers
        self.dropout_rate = dropout_rate
        self.num_classes = num_classes
        self.device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
class Model(nn.Module):
    def __init__(self, config):
        super(Model, self).__init__()
        self.embedding = nn.Embedding(num_embeddings=5000, 
                                      embedding_dim=config.embedding_dim, 
                                      padding_idx=0)
        self.lstm = nn.LSTM(input_size=config.embedding_dim,
                            hidden_size=config.hidden_size,
                            num_layers=config.num_layers,
                            bidirectional=True, 
                            batch_first=True,
                            dropout=config.dropout_rate if config.num_layers > 1 else 0)
        self.fc = nn.Linear(config.hidden_size * 2, config.num_classes)
        self.dropout = nn.Dropout(config.dropout_rate)

    def forward(self, x):
        out = self.embedding(x)
        out, _ = self.lstm(out)
        out = out[:, -1, :] 
        out = self.dropout(out)
        logits = self.fc(out)
        return logits
if __name__ == "__main__":
    config = Config(dataset="test", batch_size=8, embedding_dim=64, hidden_size=64)
    model = Model(config).to(config.device)
    input_ids = torch.randint(0, 5000, (8, 32)).to(config.device)
    outputs = model(input_ids)
    print(f"输入形状: {input_ids.shape}")
    print(f"输出形状: {outputs.shape}")  