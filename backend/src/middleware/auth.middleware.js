import jwt from 'jsonwebtoken';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

/**
 * Middleware de autenticação
 * Verifica token JWT e adiciona userId ao req
 */
export const authMiddleware = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    
    if (!token) {
      return res.status(401).json({ error: 'Token não fornecido' });
    }
    
    // Verificar se sessão existe e é válida
    const session = await prisma.session.findUnique({
      where: { token },
      include: { user: true }
    });
    
    if (!session) {
      return res.status(401).json({ error: 'Sessão inválida' });
    }
    
    if (new Date() > session.expiresAt) {
      await prisma.session.delete({ where: { token } });
      return res.status(401).json({ error: 'Sessão expirada' });
    }
    
    if (!session.user.isActive) {
      return res.status(403).json({ error: 'Usuário inativo' });
    }
    
    // Decodificar token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Adicionar userId ao request
    req.userId = decoded.userId;
    req.userRole = session.user.role;
    
    next();
    
  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ error: 'Token inválido' });
    }
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ error: 'Token expirado' });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro na autenticação' });
  }
};
