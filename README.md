# Smart Contract – Secure ERC20 & Vesting

## Objectif
Développer un smart contract ERC20 sécurisé avec des mécanismes de contrôle (limite de transfert, blacklist) ainsi qu’un système de vesting permettant de distribuer les tokens dans le temps.

---

## Projet

Ce projet implémente :
- un token ERC20 personnalisé
- des règles de sécurité pour limiter les abus
- un contrat de vesting avec libération progressive des tokens
- un système de test et de déploiement avec Foundry

---

## Fonctionnalités

### Secure ERC20
- Limite de transfert par utilisateur
- Système de blacklist
- Contrôle des montants transférés

### Vesting Wallet
- Création de schedules de vesting
- Cliff + libération linéaire
- Protection contre les attaques avec ReentrancyGuard

---

## Outils

- Solidity
- Foundry
- OpenZeppelin

---
## Démonstration

### Compilation

> forge build 

<img width="842" height="161" alt="image" src="https://github.com/user-attachments/assets/6f522f70-24c9-4917-9502-e0da7daf62e2" />

### Tests

> forge test -vvv 

<img width="958" height="336" alt="image" src="https://github.com/user-attachments/assets/ad877c63-39ff-4cf2-b98d-016f65a04cf7" />

### Déploiement

> forge script script/DeployVestingWallet.s.sol:DeployVestingWallet   --rpc-url http://127.0.0.1:8545   --broadcast   -vvvv

<img width="1917" height="1036" alt="image" src="https://github.com/user-attachments/assets/cc446e0c-b099-4cba-b8dd-07d83d4a972c" />

## Résultat

Smart contracts fonctionnels
Tests validés
Déploiement automatisé avec Foundry

