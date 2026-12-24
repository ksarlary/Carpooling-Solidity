// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


contract Carpooling {
    struct Ride {
        address driver;
        string start; //Endroit du départ
        string destination;
        uint256 departureTime;
        uint256 seatsRemaining; //Places dispos
        uint256 fareWei; //Prix de trajet
        uint256 depositWei; //Caution pour une place
    }

    enum BookingStatus {
        None,
        Reserved,
        Present, //Passager présent
        NoShow, //Passager abscent
        Expired
    }

    uint256 public rideCount;
    mapping(uint256 => Ride) private rides; //Liste de trajets
    mapping(uint256 => mapping(address => BookingStatus)) private bookingStatuses; //Status d'un passager pour un trajet
    mapping(address => uint256) private withdrawableBalances; //Solde total d'une adresse
    uint256 private constant NO_SHOW_GRACE_PERIOD = 15 minutes; //Temps autorisé de retard
    uint256 private constant BOOKING_EXPIRY_DELAY = 24 hours; //Temps d'expiration de réservation

    // ---MODIFIERS---
    modifier onlyRideDriver(uint256 rideId){
        require(msg.sender == rides[rideId].driver, "Only this ride's driver can do this");
        _;
    }

    // ---EVENTS---
    event RideCreated(uint256 indexed rideId, address indexed driver);
    event SeatBooked(uint256 indexed rideId, address indexed passenger);
    event BookingSettled(uint256 indexed rideId, address passenger, BookingStatus status);
    event FundsWithdrawn(address indexed account, uint256 amountWei);

    // ---METHODS---
    function createRide(
        string calldata _start,
        string calldata _destination,
        uint256 _departureTime,
        uint256 _seats,
        uint256 _fareWei,
        uint256 _depositWei
    ) external returns (uint256 rideId) {
        require(_departureTime > block.timestamp &&
        _seats > 0 &&
        _depositWei > 0,
        "Departure time should be in the future, available seats and deposit amount higher than 0");
        Ride memory newRide = Ride (msg.sender, _start, _destination, _departureTime, _seats, _fareWei, _depositWei);
        rideCount++;
        rideId = rideCount;
        rides[rideCount] = newRide;
        emit RideCreated(rideId, msg.sender);
        return rideId;
    }

    function getRide(uint256 rideId) external view returns (Ride memory){
        require(rideId > 0 && rideId <= rideCount, "Incorrect rideId");
        return rides[rideId];
    }

    function getBookingStatus(uint256 rideId, address passenger) external view returns (BookingStatus){
        require(rideId > 0 && rideId <= rideCount, "Incorrect rideId");
        return bookingStatuses[rideId][passenger];
    }

    function bookSeat(uint256 rideId) external payable {
        require (rides[rideId].seatsRemaining > 0 &&
        rides[rideId].departureTime > block.timestamp &&
        rides[rideId].driver != msg.sender &&
        bookingStatuses[rideId][msg.sender] == BookingStatus.None &&
        (rides[rideId].fareWei + rides[rideId].depositWei) == msg.value,
        "Cannot book this ride. Verify that you are not its driver, its remaining seats, departure time and that you haven't already booked it."
        );
        rides[rideId].seatsRemaining -= 1;
        bookingStatuses[rideId][msg.sender] = BookingStatus.Reserved;
        emit SeatBooked(rideId, msg.sender);
    }


    function confirmPresence(uint256 rideId, address passenger) external onlyRideDriver(rideId) {
        Ride storage ride = rides[rideId];

        // Vérifier que la réservation est active
        require(bookingStatuses[rideId][passenger] == BookingStatus.Reserved, "No active booking");

        // Vérifier les délais
        require(block.timestamp >= ride.departureTime, "Ride has not started yet");
        require(block.timestamp < ride.departureTime + BOOKING_EXPIRY_DELAY, "Booking has expired");

        bookingStatuses[rideId][passenger] = BookingStatus.Present;

        // Créditer le conducteur et rembourser la caution au passager
        withdrawableBalances[ride.driver] += ride.fareWei;
        withdrawableBalances[passenger] += ride.depositWei;

        emit BookingSettled(rideId, passenger, BookingStatus.Present);
    }


    function markNoShow(uint256 rideId, address passenger) external onlyRideDriver(rideId) {
        Ride storage ride = rides[rideId];

        // Vérifier que la réservation est active
        require(bookingStatuses[rideId][passenger] == BookingStatus.Reserved, "No active booking");

        // Vérifier les délais
        require(block.timestamp >= ride.departureTime + NO_SHOW_GRACE_PERIOD, "Grace period has not ended yet");
        require(block.timestamp < ride.departureTime + BOOKING_EXPIRY_DELAY, "Booking has expired");

        bookingStatuses[rideId][passenger] = BookingStatus.NoShow;

        // Attribuer la caution au conducteur et rembourser le prix au passager
        withdrawableBalances[ride.driver] += ride.depositWei;
        withdrawableBalances[passenger] += ride.fareWei;

        emit BookingSettled(rideId, passenger, BookingStatus.NoShow);
    }


    function expireBooking(uint256 rideId, address passenger) external {
        Ride storage ride = rides[rideId];

        // Vérifier que la réservation est active
        require(bookingStatuses[rideId][passenger] == BookingStatus.Reserved, "No active booking");

        // Vérifier que les 24 heures sont écoulées
        require(block.timestamp >= ride.departureTime + BOOKING_EXPIRY_DELAY, "Booking has not expired yet");

        bookingStatuses[rideId][passenger] = BookingStatus.Expired;

        // Rembourser le prix du trajet et la caution au passager
        withdrawableBalances[passenger] += ride.fareWei + ride.depositWei;

        emit BookingSettled(rideId, passenger, BookingStatus.Expired);
    }

    function getWithdrawableBalance(address account) external view returns (uint256 amountWei) {
        return withdrawableBalances[account];
    }

    function withdraw() external {
        uint256 amountWei = withdrawableBalances[msg.sender];

        // Vérifier que le solde est positif
        require(amountWei > 0, "No funds to withdraw");

        // Remettre le solde à zéro avant le transfert
        withdrawableBalances[msg.sender] = 0;

        // Envoyer les fonds à l'utilisateur
        (bool success, ) = msg.sender.call{value: amountWei}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(msg.sender, amountWei);
    }

    // Pas de constructeur
}