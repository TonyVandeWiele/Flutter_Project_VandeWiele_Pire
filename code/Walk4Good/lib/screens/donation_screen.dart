import 'package:Walk4Good/style/spacings.dart';
import 'package:Walk4Good/widgets/dialog_charity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:Walk4Good/style/font.dart';
import 'package:Walk4Good/widgets/card_charity.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class DonationScreen extends StatefulWidget {
  const DonationScreen({super.key});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  // Créez la liste d'associations caritatives
  List<dynamic> charityData = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchData(); // Appel de fetchData lors de l'initialisation de l'écran
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(
                left: kSpacingS,
                right: kSpacingS,
                top: kSpacingL,
                bottom: kSpacingL),
            child: Text(
              "Evènements Caritatifs en cours",
              style: kTextBlackS,
            ),
          ),
          _loading
              ? const CircularProgressIndicator()
              : Expanded(
                  child: ListView.builder(
                    itemCount: charityData.length,
                    itemBuilder: (context, index) {
                      final data = charityData[index];
                      return CardCharity(
                        name: data["name"],
                        cause: data["cause"],
                        location: data["country"] + ", " + data["state"],
                        score: data["encompass_score"],
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return DialogCharity(
                                name: data["name"],
                                url: data["organization_url"],
                                description: data["mission"],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  void fetchData() async {
    HttpLink httpLink = HttpLink("https://data.charitynavigator.org");
    AuthLink authLink = AuthLink(
      getToken: () async => 'Bearer ${dotenv.env['API_KEY']}',
    );

    AuthLink apiKey = AuthLink(
      getToken: () async => dotenv.env['API_KEY'],
      headerKey: 'Stellate-Api-Token',
    );
    Link link = authLink.concat(apiKey).concat(httpLink);
    GraphQLClient qlClient = GraphQLClient(
      link: link,
      cache: GraphQLCache(
        store: HiveStore(),
      ),
    );

    try {
      QueryResult queryResult = await qlClient.query(
        QueryOptions(
          document: gql('''
                      query PublicSearchFaceted {
                            publicSearchFaceted {
                              size
                              result_count
                              results {
                                name
                                mission
                                organization_url
                                encompass_score
                                encompass_star_rating
                                encompass_publication_date
                                cause
                                street
                                street2
                                city
                                state
                                country
                                }
                              }
                            }
                    '''),
        ),
      );

      if (queryResult.hasException) {
        if (kDebugMode) {
          print(queryResult.exception.toString());
        }
      } else {
        setState(() {
          /*// Filtrer les résultats pour inclure uniquement les organisations des USA
          charityData = queryResult.data!['publicSearchFaceted']['results']
              .where((charity) => charity['state'] == 'DC')
              .toList();*/

          charityData = queryResult.data!['publicSearchFaceted']['results'];
          _loading = false;
        });
        if (kDebugMode) {
          print(charityData[1]['name']);
        }
      }
    } catch (error) {
      if (kDebugMode) {
        print('Erreur de connexion: $error');
      }
    }
  }
}
