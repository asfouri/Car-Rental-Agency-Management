package ma.uir.awd.model;

import javax.persistence.*;

import java.time.LocalDate;

@Entity
@Table(name = "customer_profiles")
public class CustomerProfile {
    @Id
    @Column(name = "user_id")
    private Long id;

    @Column(name = "driving_licence_no")
    private String drivingLicenceNo;

    @Column(name = "licence_expiry_date")
    private LocalDate licenceExpiryDate;

    @Column(name = "address")
    private String address;

    @MapsId
    @OneToOne
    @JoinColumn(name = "user_id")
    private User user;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getDrivingLicenceNo() { return drivingLicenceNo; }
    public void setDrivingLicenceNo(String drivingLicenceNo) { this.drivingLicenceNo = drivingLicenceNo; }

    public LocalDate getLicenceExpiryDate() { return licenceExpiryDate; }
    public void setLicenceExpiryDate(LocalDate licenceExpiryDate) { this.licenceExpiryDate = licenceExpiryDate; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
}
