const User = require('../models/userModel');

describe('User Model Unit Test', () => {
  it('should create a new user object', () => {
    const userData = {
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'student'
    };
    const user = new User(userData);
    expect(user.name).toBe(userData.name);
    expect(user.email).toBe(userData.email);
    expect(user.role).toBe(userData.role);
  });

  it('should allow setting department for HOD role', () => {
    const user = new User({ role: 'hod', department: 'IT' });
    expect(user.department).toBe('IT');
  });

  it('should store eSignature as a string path', () => {
    const user = new User({ eSignature: 'uploads/signature.png' });
    expect(user.eSignature).toBe('uploads/signature.png');
  });

  it('should correctly map hallResponsibility for managers', () => {
    const user = new User({ role: 'hallmanager', hallResponsibility: 'Main Hall' });
    expect(user.hallResponsibility).toBe('Main Hall');
  });
});
