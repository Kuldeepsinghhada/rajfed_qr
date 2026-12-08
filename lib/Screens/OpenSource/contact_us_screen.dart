import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Us")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Head Office Details Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        "Rajasthan State Co-operative\nMarketing Federation Ltd.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "4, Bhawani Singh Road, JAIPUR - 302001 (Raj.)",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      // Phone Numbers
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.phone,
                            size: 18,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                const Text(
                                  "Phone No:- ",
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => openDialer("0141-2740231"),
                                  child: const Text(
                                    "0141-2740231",
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Text(", "),
                                InkWell(
                                  onTap: () => openDialer("0141-2740439"),
                                  child: const Text(
                                    "2740439",
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Text(", "),
                                InkWell(
                                  onTap: () => openDialer("0141-2740537"),
                                  child: const Text(
                                    "2740537",
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Fax
                      Row(
                        children: [
                          const Icon(
                            Icons.print_outlined,
                            size: 18,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Fax:- 0141-2740108, 2740457",
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Email
                      Row(
                        children: [
                          const Icon(
                            Icons.mail_outline,
                            size: 18,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Email:- ",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            onTap: () => openEmail("rajfed@yahoo.com"),
                            child: const Text(
                              "rajfed@yahoo.com",
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Website
                      Row(
                        children: [
                          const Icon(
                            Icons.language,
                            size: 18,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Website: ",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            onTap: () => openWebsite("www.rajfed.in"),
                            child: const Text(
                              "www.rajfed.in",
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Location / Gram
                      Row(
                        children: [
                          const Icon(
                            Icons.location_city_outlined,
                            size: 18,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "RAJFED, Jaipur",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Toll Free Quick Call Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "टोल फ्री नं. (Toll Free No.)",
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              "18001806001",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => openDialer("18001806001"),
                        icon: const Icon(
                          Icons.phone,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Call Now",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Head Office Section
              const Card(elevation: 2, child: HeadquartersSection()),
              const SizedBox(height: 12),

              // Regional Offices Section
              Card(
                elevation: 2,
                child: RegionalOfficesSection(
                  offices: offices,
                  onDial: openDialer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable component for headquarters section
class HeadquartersSection extends StatelessWidget {
  const HeadquartersSection({super.key});

  final List<_HeadquartersBranch> branches = const [
    _HeadquartersBranch(
      title: "प्रशासन",
      contacts: [
        _HeadquartersContact(
          sno: 1,
          name: "डॉ समित शर्मा",
          subtitle: "आई.ए.एस. प्रशासक",
          phones: [],
        ),
        _HeadquartersContact(
          sno: 2,
          name: "श्री सौरभ स्वामी",
          subtitle: "आई.ए.एस प्रबंध निदेशक",
          phones: ["2740630"],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "वित्त एवं लेखा",
      contacts: [
        _HeadquartersContact(
          sno: 3,
          name: "श्री हरी सिंह मीणा",
          subtitle: "महाप्रबंधक (वित्त एवं लेखा)",
          phones: ["2740418"],
        ),
        _HeadquartersContact(
          sno: 4,
          name: "श्रीमती शालिनी लुहाडिया",
          subtitle: "उप महाप्रबंधक(लेखा)",
          phones: ["2740351"],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "वाणिज्य शाखा",
      contacts: [
        _HeadquartersContact(
          sno: 5,
          name: "श्री संदीप खण्डेलवाल",
          subtitle: "महाप्रबंधक (वाणिज्य)",
          phones: ["2740076"],
          fax: "2740108 (टेलिफैक्स)",
        ),
        _HeadquartersContact(
          sno: 6,
          name: "श्री बाबूदीन",
          subtitle: "वरिष्ठ प्रबन्धक",
          phones: ["2740076"],
        ),
        _HeadquartersContact(
          sno: 7,
          name: "श्री दिलीप पारीक",
          subtitle: "उप रजिस्ट्रार (भंडारण)",
          phones: ["2740108"],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "कृषि आदान शाखा",
      contacts: [
        _HeadquartersContact(
          sno: 8,
          name: "श्रीमती अभिलाषा पारीक",
          subtitle: "महाप्रबंधक (कृषि आदान)",
          phones: ["2740457"],
          fax: "2740457",
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "मानव संसाधन विकास",
      contacts: [
        _HeadquartersContact(
          sno: 9,
          name: "डाॅ. अमित शर्मा",
          subtitle: "महाप्रबंधक (मा.सं.वि.)",
          phones: ["2740418"],
        ),
        _HeadquartersContact(
          sno: 10,
          name: "श्री बाबुदीन",
          subtitle: "वरिष्ट प्रबंधक",
          phones: ["2740364"],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "सहकारी पशुआहार फैक्ट्री",
      contacts: [
        _HeadquartersContact(
          sno: 11,
          name: "श्री हरी सिंह मीणा",
          subtitle: "महाप्रबंधक (फैक्ट्री)",
          phones: ["0141 4895799"],
          email: "cattlefeedfactory@gmail.com",
        ),
        _HeadquartersContact(
          sno: 12,
          name: "श्रीमती गजेंद्र सिंह चोहान",
          subtitle: "प्रबंधक (फैक्ट्री)",
          phones: [],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "गैस शाखा",
      contacts: [
        _HeadquartersContact(
          sno: 13,
          name: "श्री कर्मवीर चौधरी",
          subtitle: "प्रभारी (गैस)",
          phones: ["2740203", "2740684"],
        ),
      ],
    ),
    _HeadquartersBranch(
      title: "IT Cell",
      contacts: [
        _HeadquartersContact(
          sno: 14,
          name: "श्री नरेन्द्र सिंह भाटी",
          subtitle: "प्रभारी (आई.टी.)",
          phones: ["2744910"],
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      initiallyExpanded: false,
      title: const Text(
        "मुख्यालय (Head Office)",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        "राजफैड में कार्यरत अधिकारियों के कार्यालय व निवास के दूरभाष नंबर",
        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        ListView.separated(
          itemCount: branches.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final branch = branches[index];
            return Card(
              elevation: 1.5,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...branch.contacts.map((contact) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Serial Number Badge
                                  Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.only(
                                      right: 8,
                                      top: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.blue.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      "${contact.sno}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          contact.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        if (contact.subtitle != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 2,
                                            ),
                                            child: Text(
                                              contact.subtitle!,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (contact.phones.isNotEmpty ||
                                  contact.fax != null ||
                                  contact.email != null) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  children: [
                                    ...contact.phones.map((phone) {
                                      return InkWell(
                                        onTap: () => openDialer(phone),
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 2,
                                            horizontal: 4,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.phone,
                                                color: Colors.green,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                phone,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                    if (contact.fax != null)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.print_outlined,
                                              color: Colors.grey,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "फैक्स: ${contact.fax}",
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (contact.email != null)
                                      InkWell(
                                        onTap: () => openEmail(contact.email!),
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 2,
                                            horizontal: 4,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.mail_outline,
                                                color: Colors.blue,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                contact.email!,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.blue,
                                                  decoration:
                                                      TextDecoration.underline,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _HeadquartersBranch {
  final String title;
  final List<_HeadquartersContact> contacts;
  const _HeadquartersBranch({required this.title, required this.contacts});
}

class _HeadquartersContact {
  final int sno;
  final String name;
  final String? subtitle;
  final List<String> phones;
  final String? fax;
  final String? email;

  const _HeadquartersContact({
    required this.sno,
    required this.name,
    this.subtitle,
    this.phones = const [],
    this.fax,
    this.email,
  });
}

// Reusable component for regional offices
class RegionalOfficesSection extends StatelessWidget {
  final List<OfficeInfo> offices;
  final void Function(String) onDial;
  const RegionalOfficesSection({
    super.key,
    required this.offices,
    required this.onDial,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      initiallyExpanded: false,
      title: const Text(
        "क्षेत्रीय कार्यालय (Regional Offices)",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        "क्षेत्रीय अधिकारियों का नाम, पता व फोन नम्बर",
        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        ListView.separated(
          itemCount: offices.length,
          padding: const EdgeInsets.symmetric(vertical: 4),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final office = offices[index];
            return OfficeInfoTile(office: office, onDial: onDial);
          },
          separatorBuilder: (context, index) => const SizedBox(height: 6),
        ),
      ],
    );
  }
}

// Reusable tile for office info
class OfficeInfoTile extends StatelessWidget {
  final OfficeInfo office;
  final void Function(String) onDial;
  const OfficeInfoTile({super.key, required this.office, required this.onDial});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Region Badge + Officer Name
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Text(
                    "${office.sno}. ${office.region}",
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    office.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Colors.grey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    office.address,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.grey[800],
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Contact Numbers & Fax
            Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                // Phone (Landline)
                InkWell(
                  onTap: () => onDial(office.phone),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phone, color: Colors.green, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          office.phone,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Mobile
                InkWell(
                  onTap: () => onDial(office.mobile),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.phone_android,
                          color: Colors.green,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          office.mobile,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Fax
                if (office.fax != null && office.fax!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.print_outlined,
                          color: Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "फैक्स: ${office.fax}",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void openDialer(String phoneNumber) async {
  // Extract digits and '+'
  final cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
  if (cleaned.isEmpty) return;

  // If it's a 7-digit local number (Jaipur landline), add Jaipur STD code 0141
  final numberToDial = cleaned.length == 7 ? '0141$cleaned' : cleaned;
  final uri = Uri(scheme: 'tel', path: numberToDial);

  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await launchUrl(uri);
    }
  } catch (e) {
    debugPrint('Could not launch dialer: $e');
  }
}

void openEmail(String email) async {
  final body =
      "Hello Support Team,\n\n"
      "I am facing an issue with <briefly describe issue>.\n\n"
      "Here are my details:\n\n"
      "- Name:\n"
      "- Registered Phone:\n\n"
      "Thank you.";

  final uri = Uri(
    scheme: 'mailto',
    path: email.trim(),
    query: 'subject=Support&body=$body',
  );

  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await launchUrl(uri);
    }
  } catch (e) {
    debugPrint('Could not launch email client: $e');
  }
}

void openWebsite(String url) async {
  String formattedUrl = url.trim();
  if (!formattedUrl.startsWith('http://') &&
      !formattedUrl.startsWith('https://')) {
    formattedUrl = 'https://$formattedUrl';
  }
  final uri = Uri.parse(formattedUrl);
  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    debugPrint('Could not launch website: $e');
  }
}

class OfficeInfo {
  final int sno;
  final String region;
  final String name;
  final String address;
  final String phone;
  final String mobile;
  final String? fax;

  const OfficeInfo({
    required this.sno,
    required this.region,
    required this.name,
    required this.address,
    required this.phone,
    required this.mobile,
    this.fax,
  });
}

final List<OfficeInfo> offices = const [
  OfficeInfo(
    sno: 1,
    region: "अजमेर",
    name: "श्री सोहन सिंह",
    address: "बी-109, दांतानगर, जटिया हिल्स, लोहागल़ रोड्, अजमेर",
    phone: "0145-2433107",
    mobile: "94144-27260",
    fax: "0145-2621429",
  ),
  OfficeInfo(
    sno: 2,
    region: "भरतपुर",
    name: "श्री चन्द्र भान पाराशर",
    address: "115, कृष्णा नगर,भरतपुर",
    phone: "05644-222490",
    mobile: "94605-06346",
    fax: "05644-229977",
  ),
  OfficeInfo(
    sno: 3,
    region: "बीकानेर",
    name: "श्री उमाकांत व्यास",
    address: "ए-97, सादुलगंज, बीकानेर",
    phone: "0151-2545282",
    mobile: "96360-09888",
    fax: "0151-2545282",
  ),
  OfficeInfo(
    sno: 4,
    region: "जयपुर",
    name: "श्रीमती नेहा झवर",
    address: "4, भवानी सिंह रोड, जयपुर",
    phone: "0141-2740753",
    mobile: "98714-42778",
    fax: "0141-2740753",
  ),
  OfficeInfo(
    sno: 5,
    region: "जोधपुर",
    name: "श्री राकेश पुरोहित",
    address: "राजीव गांधी सहकार भवन, कमरा नं. 202 द्वितीय मंजिल, जोधपुर",
    phone: "0291-2639544",
    mobile: "94138-71737",
    fax: "0291-2639544",
  ),
  OfficeInfo(
    sno: 6,
    region: "कोटा",
    name: "श्री विष्णु द्त्त शर्मा",
    address: "20-बी,न्यू काॅलोनी, गुमानपुरा, कोटा",
    phone: "0744-2366242",
    mobile: "86194-10225",
    fax: "0744-2366242",
  ),
  OfficeInfo(
    sno: 7,
    region: "श्रीगंगानगर",
    name: "श्री हरी सिंह",
    address: "101-ए, अशोक नगर, श्रीगंगानगर",
    phone: "0154-2470783",
    mobile: "93519-88106",
    fax: "0154-2480023",
  ),
  OfficeInfo(
    sno: 8,
    region: "उदयपुर",
    name: "श्री वी.एन. सिंह",
    address: "23, पदमिनी मार्ग, रविन्द्र नगर, उदयपुर",
    phone: "0294-2490302",
    mobile: "94147 59184",
    fax: "0294-2490302",
  ),
];
