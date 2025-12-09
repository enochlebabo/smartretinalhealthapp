import torch
import torch.nn as nn
import torchvision.models as models

class DualBranchFusionModel(nn.Module):
    def __init__(self, num_classes=4):
        super(DualBranchFusionModel, self).__init__()
        
        # --- Branch 1: CNN (ResNet18) ---
        # Captures local features (edges, textures)
        resnet = models.resnet18(pretrained=True)
        self.cnn_extractor = nn.Sequential(*list(resnet.children())[:-1]) # Remove classification head
        self.cnn_fc = nn.Linear(512, 256) # Project to 256 dim
        
        # --- Branch 2: Vision Transformer (Simulated) ---
        # Captures global context (retinal layer relationships)
        # Note: In a real training setup, you would load 'deit_small_patch16_224'
        # Here we use a standard TransformerEncoder for the architecture demo
        self.vit_patch_embed = nn.Conv2d(3, 768, kernel_size=16, stride=16)
        encoder_layer = nn.TransformerEncoderLayer(d_model=768, nhead=8)
        self.transformer = nn.TransformerEncoder(encoder_layer, num_layers=6)
        self.vit_fc = nn.Linear(768, 256) # Project to 256 dim

        # --- Fusion Layer ---
        self.fusion_fc = nn.Sequential(
            nn.Linear(256 + 256, 128),
            nn.ReLU(),
            nn.Dropout(0.3),
            nn.Linear(128, num_classes)
        )

    def forward(self, x):
        # 1. CNN Path
        x_cnn = self.cnn_extractor(x)
        x_cnn = x_cnn.view(x_cnn.size(0), -1)
        feat_cnn = self.cnn_fc(x_cnn)

        # 2. Transformer Path (Simplified logic for demo)
        # Flatten image into patches for Transformer
        x_vit = self.vit_patch_embed(x) # [Batch, 768, 14, 14]
        x_vit = x_vit.flatten(2).permute(2, 0, 1) # [196, Batch, 768]
        x_vit = self.transformer(x_vit)
        x_vit = x_vit.mean(dim=0) # Global Average Pooling over tokens
        feat_vit = self.vit_fc(x_vit)

        # 3. Fusion
        # Concatenate features from both brains
        combined = torch.cat((feat_cnn, feat_vit), dim=1)
        output = self.fusion_fc(combined)
        
        return output
