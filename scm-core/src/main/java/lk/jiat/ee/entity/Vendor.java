package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "vendor")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "Vendor.getAllVendors", query = "SELECT v FROM Vendor v"),
        @NamedQuery(name = "Vendor.findVendorFromEmail", query = "SELECT v FROM Vendor v WHERE v.contactEmail=:email")
})
public class Vendor {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @Column(name = "company_name")
    private String companyName;
    @Column(name = "country_code")
    private String countryCode;
    @Column(name = "rating_score")
    private double ratingScore;
    @Column(name = "contact_email", unique = true)
    private String contactEmail;
}
