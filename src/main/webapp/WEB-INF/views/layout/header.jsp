<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>AutoLoc</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 0; background-color: #f4f5f7; }
        .navbar { display: flex; justify-content: space-between; align-items: center; background: white; padding: 15px 30px; border-bottom: 1px solid #e0e0e0; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .logo { font-weight: 900; font-size: 24px; text-decoration: none; color: #111; letter-spacing: -1px; }
        .nav-links a { text-decoration: none; color: #444; margin-right: 25px; font-weight: 500; font-size: 15px; }
        .nav-links a:hover { color: #000; }
        .user-info { display: flex; gap: 15px; align-items: center; font-size: 14px; }
        .role-badge { background: #e0e0e0; padding: 3px 8px; border-radius: 12px; font-weight: bold; font-size: 11px; margin-right: 5px; }
        .main-content { padding: 30px; max-width: 1200px; margin: 0 auto; }
        .btn { padding: 8px 15px; background: #1a1a1a; color: white; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; font-size: 14px; display: inline-block; }
        .btn:hover { background: #333; }
        .btn-danger { background: #d9534f; }
        .btn-outline { background: transparent; border: 1px solid #ccc; color: #333; }
        .card { background: white; border-radius: 8px; padding: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); margin-bottom: 20px; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th { text-align: left; padding: 12px; border-bottom: 2px solid #eee; color: #666; font-weight: 600; }
        td { padding: 12px; border-bottom: 1px solid #eee; }
        .status-available { color: #2e7d32; background: #e8f5e9; padding: 3px 8px; border-radius: 12px; font-size: 12px; }
        .status-rented { color: #c62828; background: #ffebee; padding: 3px 8px; border-radius: 12px; font-size: 12px; }
        .status-maintenance { color: #f57f17; background: #fff8e1; padding: 3px 8px; border-radius: 12px; font-size: 12px; }
    </style>
</head>
<body>
    <nav class="navbar">
        <a href="${pageContext.request.contextPath}/home.action" class="logo">AutoLoc</a>
        <div class="nav-links">
            <c:choose>
                <c:when test="${sessionScope.user.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin-dashboard.action">Dashboard</a>
                    <a href="${pageContext.request.contextPath}/admin-users.action">Utilisateurs</a>
                    <a href="${pageContext.request.contextPath}/admin-categories.action">Catégories</a>
                </c:when>
                <c:when test="${sessionScope.user.role == 'AGENT'}">
                    <a href="${pageContext.request.contextPath}/agent-reservations.action">Réservations</a>
                    <a href="${pageContext.request.contextPath}/admin-vehicles.action">Flotte</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/home.action">Accueil</a>
                    <a href="${pageContext.request.contextPath}/catalogue.action">Véhicules</a>
                    <a href="${pageContext.request.contextPath}/mes-reservations.action">Mes réservations</a>
                    <a href="${pageContext.request.contextPath}/mes-factures.action">Mes factures</a>
                </c:otherwise>
            </c:choose>
        </div>
        <div class="user-info">
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <span class="role-badge">${sessionScope.user.role}</span>
                    <span><strong>${sessionScope.user.prenom} ${sessionScope.user.nom}</strong></span>
                    <a href="${pageContext.request.contextPath}/logout.action" style="color: #d9534f; text-decoration: none;">Déconnexion</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.action" class="btn">Connexion</a>
                    <a href="${pageContext.request.contextPath}/register.action" class="btn btn-outline">S'inscrire</a>
                </c:otherwise>
            </c:choose>
        </div>
    </nav>
    <div class="main-content">