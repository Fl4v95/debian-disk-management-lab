#!/bin/bash

# ==========================================
# ÉTAPE 1 : Formatage du disque
# ==========================================
echo "1. Formatage du disque en ext4..."
# L'option -F force le formatage si le disque a déjà été préparé avant
sudo mkfs.ext4 -F /dev/sdb


# ==========================================
# ÉTAPE 2 : Récupérer la carte d'identité (UUID)
# ==========================================
# Définition : L'UUID est un numéro unique mondial pour ton disque. 
# Comme ça, même si Linux change sa lettre (/dev/sdb en /dev/sdc), il le reconnaîtra toujours !
UUID_DISQUE=$(blkid -s UUID -o value /dev/sdb)
echo "-> La carte d'identité (UUID) de ton disque est : $UUID_DISQUE"


# ==========================================
# ÉTAPE 3 : Création du dossier d'accueil
# ==========================================
echo "3. Création du dossier d'accueil..."
sudo mkdir -p /mnt/partage_interne


# ==========================================
# ÉTAPE 4 : Montage automatique sans doublon
# ==========================================
echo "4. Configuration du montage automatique..."
LIGNE_FSTAB="UUID=$UUID_DISQUE /mnt/partage_interne ext4 defaults 0 2"

# On vérifie si la ligne existe déjà dans le fichier /etc/fstab
if grep -q "$UUID_DISQUE" /etc/fstab; then
    echo "-> Le disque est déjà configuré dans /etc/fstab. On ne touche à rien pour éviter les doublons !"
else
    # Si l'UUID n'y est pas, on l'ajoute proprement à la fin du fichier
    echo "$LIGNE_FSTAB" | sudo tee -a /etc/fstab
    echo "-> Ligne ajoutée avec succès dans /etc/fstab."
fi

# On force Linux à appliquer le montage immédiatement
sudo mount -a


# ==========================================
# ÉTAPE 5 : Gestion intelligente du groupe
# ==========================================
echo "5. Gestion du groupe 'equipe'..."
# On vérifie si le groupe existe déjà
if getent group equipe > /dev/null; then
    echo "-> Le groupe 'equipe' existe déjà."
else
    sudo groupadd equipe
    echo "-> Groupe 'equipe' créé avec succès."
fi


# ==========================================
# ÉTAPE 6 : Gestion intelligente des utilisateurs
# ==========================================
echo "6. Gestion des utilisateurs (Alice et Bob)..."
for user in alice bob; do
    # On vérifie si l'utilisateur existe déjà
    if id "$user" &>/dev/null; then
        echo "-> L'utilisateur $user existe déjà."
        # Par sécurité, on s'assure qu'il est bien dans le groupe equipe
        sudo usermod -aG equipe "$user"
    else
        # -m crée son dossier personnel (home) automatiquement
        sudo useradd -m -G equipe "$user"
        echo "-> Utilisateur $user créé et ajouté au groupe 'equipe'."
    fi
done


# ==========================================
# ÉTAPE 7 : Sécurisation du dossier partagé
# ==========================================
echo "7. Application des permissions de sécurité..."
# Le propriétaire devient root, et le groupe propriétaire devient 'equipe'
sudo chown -R root:equipe /mnt/partage_interne
# Le groupe a tous les droits (7), les étrangers n'ont aucun droit (0) -> 770
sudo chmod -R 770 /mnt/partage_interne

echo "=== Terminé ! Ton lab est prêt et sécurisé ! ==="