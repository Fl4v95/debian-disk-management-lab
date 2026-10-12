#!/bin/bash

# Préparer et formater le disque
# Le format ext4 est le standard de rangement sous Linux
sudo mkfs.ext4 /dev/sdb

# Créer l'emplacement d'accueil et monter le disque
sudo mkdir -p /mnt/partage_interne
sudo mount /dev/sdb /mnt/partage_interne

# Rendre le montage automatique au redémarrage
# L'option -a (append) permet d'ajouter la ligne à la fin du fichier sans effacer le reste
echo "/dev/sdb /mnt/partage_interne ext4 defaults 0 2" | sudo tee -a /etc/fstab

# Créer les utilisateurs et un groupe de partage
sudo groupadd equipe
sudo useradd -m -G equipe alice
sudo useradd -m -G equipe bob

# Configurer les permissions de sécurité du dossier
sudo chown -R root:equipe /mnt/partage_interne
sudo chmod -R 770 /mnt/partage_interne






