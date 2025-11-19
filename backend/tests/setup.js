// Test setup and global configurations
import dotenv from 'dotenv';

// Load test environment variables
dotenv.config({ path: '.env.test' });

// Global test utilities can be added here
global.testUtils = {
  // Helper para criar token JWT de teste
  createMockToken: (userId) => {
    // Implementar se necessário
  },
};
