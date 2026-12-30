import HomeClient from "./HomeClient";

export const metadata = {
  alternates: { canonical: "https://musiq.aprameyakannan.com/" },
};

export default function Home() {
  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify({
            "@context": "https://schema.org",
            "@type": "WebSite",
            name: "MusIQ",
            url: "https://musiq.aprameyakannan.com/",
            description: "Discover and rate music with the MusIQ iOS app.",
          }),
        }}
      />
      <HomeClient />
    </>
  );
}
