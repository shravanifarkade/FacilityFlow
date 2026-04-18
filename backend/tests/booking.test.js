const Booking = require('../models/bookingModel');

describe('Booking Model Unit Test', () => {
  it('should create a booking with default Pending status', () => {
    const booking = new Booking({
      hall: 'Main Auditorium',
      date: '2026-05-01',
      eventName: 'Science Fest'
    });
    expect(booking.status).toBe('Pending');
  });

  it('should correctly store timeSlots as an array', () => {
    const slots = ['10:00 AM - 11:00 AM', '11:00 AM - 12:00 PM'];
    const booking = new Booking({
      timeSlots: slots
    });
    expect(booking.timeSlots).toHaveLength(2);
    expect(booking.timeSlots[0]).toBe(slots[0]);
  });

  it('should initialize hiddenBy as an empty array', () => {
    const booking = new Booking({});
    expect(Array.isArray(booking.hiddenBy)).toBe(true);
    expect(booking.hiddenBy).toHaveLength(0);
  });

  it('should store totalPersons as a number', () => {
    const booking = new Booking({ totalPersons: 50 });
    expect(typeof booking.totalPersons).toBe('number');
    expect(booking.totalPersons).toBe(50);
  });

  it('should store rejectionReason as a string', () => {
    const reason = 'Hall already booked for maintenance';
    const booking = new Booking({ rejectionReason: reason });
    expect(booking.rejectionReason).toBe(reason);
  });
});
